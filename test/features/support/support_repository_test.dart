import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:tuvicuatoi/features/support/data/support_repository.dart';
import 'package:tuvicuatoi/features/support/domain/support_models.dart';

Map<String, dynamic> _ticket(String id, String status, String at) => {
  'id': id,
  'ticket_code': 'TK-$id',
  'status': status,
  'unread_customer_count': 1,
  'last_message_at': at,
};

Map<String, dynamic> _message(String id, String role, String at) => {
  'id': id,
  'ticket_id': 't1',
  'sender_role': role,
  'sender_display_name': role == 'customer' ? 'Bạn' : 'CSKH',
  'body': 'tin $id',
  'created_at': at,
};

(Dio, DioAdapter, SupportRepository) _make() {
  final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
  final adapter = DioAdapter(dio: dio);
  return (dio, adapter, SupportRepository(dio));
}

void main() {
  test('đổi session lấy JWT một lần rồi dùng lại cho các lần sau', () async {
    final (_, adapter, repository) = _make();
    var refreshes = 0;
    adapter.onPost('/auth/refresh/', (server) {
      refreshes++;
      server.reply(200, {'access_token': 'jwt-1'});
    });
    adapter.onGet(
      '/v1/support/tickets',
      (server) => server.reply(200, {'success': true, 'items': []}),
      headers: {'Authorization': 'Bearer jwt-1'},
    );

    expect(await repository.latestOpenTicket(), isNull);
    expect(await repository.latestOpenTicket(), isNull);
    expect(refreshes, 1);
  });

  test('chọn phiếu còn mở có tin gần nhất, bỏ qua phiếu đã xong', () async {
    final (_, adapter, repository) = _make();
    adapter.onPost(
      '/auth/refresh/',
      (s) => s.reply(200, {'access_token': 'j'}),
    );
    adapter.onGet(
      '/v1/support/tickets',
      (server) => server.reply(200, {
        'items': [
          _ticket('a', 'OPEN', '2026-12-01T10:00:00Z'),
          _ticket('b', 'RESOLVED', '2026-12-20T10:00:00Z'),
          _ticket('c', 'IN_PROGRESS', '2026-12-10T10:00:00Z'),
        ],
      }),
    );

    final ticket = await repository.latestOpenTicket();
    expect(ticket?.id, 'c');
    expect(ticket?.status, SupportTicketStatus.inProgress);
  });

  test('conversation xếp tin cũ → mới và nhận ra tin của khách', () async {
    final (_, adapter, repository) = _make();
    adapter.onPost(
      '/auth/refresh/',
      (s) => s.reply(200, {'access_token': 'j'}),
    );
    adapter.onGet(
      '/v1/support/tickets/t1',
      (server) => server.reply(200, {
        'ticket': _ticket('t1', 'WAITING_CUSTOMER', '2026-12-01T10:00:00Z'),
        'messages': [
          _message('2', 'staff', '2026-12-01T10:05:00Z'),
          _message('1', 'customer', '2026-12-01T10:00:00Z'),
        ],
      }),
    );

    final conversation = await repository.conversation('t1');
    expect(conversation.messages.map((m) => m.id), ['1', '2']);
    expect(conversation.messages.map((m) => m.fromCustomer), [true, false]);
    expect(conversation.ticket.status, SupportTicketStatus.waitingCustomer);
  });

  test('gặp 401 thì đổi JWT mới và thử lại đúng một lần', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
    final adapter = _ScriptedAdapter();
    dio.httpClientAdapter = adapter;

    expect(await SupportRepository(dio).latestOpenTicket(), isNull);
    expect(adapter.log, [
      'POST /auth/refresh/ -',
      'GET /v1/support/tickets Bearer jwt-1',
      'POST /auth/refresh/ -',
      'GET /v1/support/tickets Bearer jwt-2',
    ]);
  });

  test('hai yêu cầu cùng lúc chỉ đổi JWT MỘT lần', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
    final adapter = _CountingAdapter();
    dio.httpClientAdapter = adapter;
    final repository = SupportRepository(dio);

    await Future.wait([
      repository.latestOpenTicket(),
      repository.latestOpenTicket(),
      repository.latestOpenTicket(),
    ]);

    expect(adapter.refreshes, 1);
    expect(adapter.gets, 3);
  });

  test('createTicket gửi multipart và trả mã phiếu', () async {
    final (_, adapter, repository) = _make();
    adapter.onPost(
      '/auth/refresh/',
      (s) => s.reply(200, {'access_token': 'j'}),
    );
    adapter.onPost(
      '/v1/support/tickets',
      (server) => server.reply(200, {
        'success': true,
        'ticket': _ticket('new', 'OPEN', '2026-12-01T10:00:00Z'),
      }),
      data: Matchers.any,
    );

    expect(await repository.createTicket(message: 'Xin chào'), 'new');
  });

  test('sendMessage trả tin đã lưu của máy chủ', () async {
    final (_, adapter, repository) = _make();
    adapter.onPost(
      '/auth/refresh/',
      (s) => s.reply(200, {'access_token': 'j'}),
    );
    adapter.onPost(
      '/v1/support/tickets/t1/messages',
      (server) => server.reply(200, {
        'message': _message('9', 'customer', '2026-12-01T10:00:00Z'),
        'ticket': _ticket('t1', 'OPEN', '2026-12-01T10:00:00Z'),
      }),
      data: Matchers.any,
    );

    final sent = await repository.sendMessage('t1', message: 'Chào');
    expect(sent.id, '9');
    expect(sent.fromCustomer, isTrue);
  });

  test('lỗi máy chủ trả về thông điệp tiếng Việt của máy chủ', () async {
    final (_, adapter, repository) = _make();
    adapter.onPost(
      '/auth/refresh/',
      (s) => s.reply(200, {'access_token': 'j'}),
    );
    adapter.onPost(
      '/v1/support/tickets',
      (server) => server.reply(400, {'detail': 'Nội dung quá dài'}),
      data: Matchers.any,
    );

    await expectLater(
      repository.createTicket(message: 'x'),
      throwsA(
        isA<SupportException>().having(
          (e) => e.message,
          'message',
          'Nội dung quá dài',
        ),
      ),
    );
  });

  test('không lấy được JWT thì báo phiên hết hạn', () async {
    final (_, adapter, repository) = _make();
    adapter.onPost('/auth/refresh/', (s) => s.reply(200, {'success': true}));

    await expectLater(
      repository.latestOpenTicket(),
      throwsA(isA<SupportException>()),
    );
  });
}

/// Trả JWT mới cho mỗi lần refresh; GET đầu tiên bị 401, GET sau thành công.
class _ScriptedAdapter implements HttpClientAdapter {
  final log = <String>[];
  var _refreshes = 0;
  var _gets = 0;

  ResponseBody _json(int status, String body) => ResponseBody.fromString(
    body,
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final auth = options.headers['Authorization']?.toString() ?? '-';
    log.add('${options.method} ${options.path} $auth');
    if (options.path.endsWith('/auth/refresh/')) {
      return _json(200, '{"access_token":"jwt-${++_refreshes}"}');
    }
    return ++_gets == 1
        ? _json(401, '{"detail":"hết hạn"}')
        : _json(200, '{"items":[]}');
  }

  @override
  void close({bool force = false}) {}
}

class _CountingAdapter implements HttpClientAdapter {
  int refreshes = 0;
  int gets = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final isRefresh = options.path.endsWith('/auth/refresh/');
    isRefresh ? refreshes++ : gets++;
    // Trễ một nhịp để các yêu cầu kia kịp vào hàng.
    await Future<void>.delayed(const Duration(milliseconds: 10));
    return ResponseBody.fromString(
      isRefresh ? '{"access_token":"jwt"}' : '{"items":[]}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
