import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/ai_chat/presentation/state/ai_chat_launcher_suppression.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/support/data/customer_support_launcher.dart';
import 'package:tuvicuatoi/features/support/data/support_repository.dart';
import 'package:tuvicuatoi/features/support/domain/support_models.dart';
import 'package:tuvicuatoi/features/support/presentation/providers/support_providers.dart';
import 'package:tuvicuatoi/features/support/presentation/support_page.dart';
import 'package:tuvicuatoi/features/support/presentation/widgets/support_message_views.dart';

import '../daily_fortune/daily_page_harness.dart';

SupportMessage _msg(
  String id,
  String body, {
  bool customer = false,
  int min = 0,
}) => SupportMessage(
  id: id,
  fromCustomer: customer,
  senderName: customer ? 'Bạn' : 'Hồng Nhung',
  body: body,
  createdAt: DateTime.now().subtract(Duration(minutes: 60 - min)),
);

class FakeSupportRepository implements SupportRepository {
  SupportTicket? openTicket;
  List<SupportMessage> messages = [];
  Object? loadError;
  final sent = <({String body, String? attachment})>[];
  final created = <({String body, String? attachment})>[];
  final failNextSends = <String>[];
  int conversationCalls = 0;
  int ticketListCalls = 0;
  Completer<void>? sendGate;

  @override
  Future<SupportTicket?> latestOpenTicket() async {
    ticketListCalls++;
    final error = loadError;
    if (error != null) throw error;
    return openTicket;
  }

  @override
  Future<SupportConversation> conversation(String ticketId) async {
    conversationCalls++;
    return SupportConversation(
      ticket:
          openTicket ??
          SupportTicket(
            id: ticketId,
            code: 'TK-9',
            status: SupportTicketStatus.open,
          ),
      messages: List.of(messages),
    );
  }

  @override
  Future<String> createTicket({
    required String message,
    String? attachmentPath,
  }) async {
    if (failNextSends.isNotEmpty) {
      throw SupportException(failNextSends.removeAt(0));
    }
    created.add((body: message, attachment: attachmentPath));
    messages = [_msg('m1', message, customer: true)];
    openTicket = const SupportTicket(
      id: 'new',
      code: 'TK-9',
      status: SupportTicketStatus.open,
    );
    return 'new';
  }

  @override
  Future<SupportMessage> sendMessage(
    String ticketId, {
    required String message,
    String? attachmentPath,
  }) async {
    await sendGate?.future;
    if (failNextSends.isNotEmpty) {
      throw SupportException(failNextSends.removeAt(0));
    }
    sent.add((body: message, attachment: attachmentPath));
    final m = _msg('s${sent.length}', message, customer: true, min: 30);
    messages = [...messages, m];
    return m;
  }
}

class _Launcher extends CustomerSupportLauncher {
  final opened = <Uri>[];

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return true;
  }
}

late FakeSupportRepository _repo;
late _Launcher _launcher;
late ProviderContainer _container;
late GoRouter _router;

Future<void> _pump(
  WidgetTester tester, {
  bool signedIn = true,
  Duration pollInterval = const Duration(seconds: 12),
  String? pickedImage,
  void Function(FakeSupportRepository repo)? seed,
}) async {
  tester.view.physicalSize = const Size(390 * 2, 800 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _repo = FakeSupportRepository();
  seed?.call(_repo);
  _launcher = _Launcher();
  final router = _router = GoRouter(
    routes: [
      GoRoute(path: '/other', builder: (_, _) => const Text('trang khác')),
      GoRoute(
        path: '/',
        builder: (_, _) => SupportPage(pollInterval: pollInterval),
      ),
      GoRoute(
        path: AppRoute.login,
        builder: (_, state) => Scaffold(
          body: Text('login:${state.uri.queryParameters['redirect']}'),
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        supportRepositoryProvider.overrideWithValue(_repo),
        customerSupportLauncherProvider.overrideWithValue(_launcher),
        supportImagePickerProvider.overrideWithValue(() async => pickedImage),
        authControllerProvider.overrideWith(
          () => FakeAuth(signedIn ? fakeSession() : null),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  _container = ProviderScope.containerOf(
    tester.element(find.byType(SupportPage)),
  );
  await tester.pump();
  await tester.pump();
}

/// Chuyển nền/trở lại theo đúng chuỗi trạng thái mà hệ điều hành báo.
void _lifecycle(WidgetTester tester, {required bool background}) {
  final steps = [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ];
  for (final s in background ? steps : steps.reversed.skip(1)) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
  if (!background) {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  }
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
}

Future<void> _tapSend(WidgetTester tester) async {
  await tester.tap(find.text('Gửi'));
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('khách chưa đăng nhập: chat mời đăng nhập, FAQ vẫn dùng được', (
    tester,
  ) async {
    await _pump(tester, signedIn: false);

    expect(find.text('Đăng nhập để chat với CSKH'), findsOneWidget);
    expect(_repo.ticketListCalls, 0);

    await tester.tap(find.text('Câu Hỏi FAQ'));
    await tester.pump();
    expect(find.text('GIẢI ĐÁP THƯỜNG GẶP'), findsOneWidget);

    await tester.tap(find.text('Chat CSKH'));
    await tester.pump();
    await tester.tap(find.text('Đăng nhập'));
    await tester.pumpAndSettle();
    expect(find.text('login:/support'), findsOneWidget);
  });

  testWidgets('chưa có phiếu: hiện lời chào, gửi tin đầu tiên mở phiếu mới', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Ban Chăm Sóc Hội Viên'), findsOneWidget);
    expect(find.textContaining('Xin chào Tùng'), findsOneWidget);

    await _type(tester, 'Mình nạp Xu chưa thấy cộng');
    await _tapSend(tester);

    expect(_repo.created.single.body, 'Mình nạp Xu chưa thấy cộng');
    expect(find.text('Mình nạp Xu chưa thấy cộng'), findsOneWidget);
    expect(find.textContaining('Xin chào Tùng'), findsNothing);
    expect(find.textContaining('TK-9'), findsOneWidget);
    // Ô nhập được xóa sau khi gửi.
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('có phiếu đang xử lý: hiện tin hai phía và trạng thái', (
    tester,
  ) async {
    await _pump(
      tester,
      seed: (repo) => repo
        ..openTicket = const SupportTicket(
          id: 't1',
          code: 'TK-7',
          status: SupportTicketStatus.inProgress,
        )
        ..messages = [
          _msg('1', 'Cho mình hỏi về đơn nạp', customer: true, min: 1),
          _msg('2', 'Bạn gửi giúp mã đơn nhé', min: 2),
        ],
    );

    expect(find.text('Cho mình hỏi về đơn nạp'), findsOneWidget);
    expect(find.text('Bạn gửi giúp mã đơn nhé'), findsOneWidget);
    expect(find.textContaining('Hồng Nhung'), findsOneWidget);
    expect(find.text('Phiếu TK-7 · Đang xử lý'), findsOneWidget);
    // Có tin rồi thì không hiện lời chào cục bộ.
    expect(find.textContaining('Xin chào Tùng'), findsNothing);
  });

  testWidgets(
    'cuộc trò chuyện dài chỉ dựng các tin đang hiện, không dựng cả 80 tin',
    (tester) async {
      await _pump(
        tester,
        seed: (repo) => repo
          ..openTicket = const SupportTicket(
            id: 't1',
            code: 'TK-1',
            status: SupportTicketStatus.inProgress,
          )
          ..messages = [
            for (var i = 0; i < 80; i++)
              _msg('m$i', 'Tin số $i', customer: i.isEven, min: i % 59),
          ],
      );

      final built =
          find.byType(SupportStaffMessage).evaluate().length +
          find.byType(SupportUserMessage).evaluate().length;
      expect(built, greaterThan(0));
      expect(built, lessThan(30));
      // Tin mới nhất ở sát ô nhập.
      expect(find.text('Tin số 79'), findsOneWidget);
    },
  );

  testWidgets('gửi lỗi: báo lỗi, "Gửi lại" gửi được và không nhân đôi tin', (
    tester,
  ) async {
    await _pump(tester);
    _repo.failNextSends.add('Không thể kết nối máy chủ.');

    await _type(tester, 'Xin trợ giúp');
    await _tapSend(tester);

    expect(find.text('Không thể kết nối máy chủ.'), findsOneWidget);
    expect(find.text('Gửi lại'), findsOneWidget);
    expect(_repo.created, isEmpty);

    await tester.tap(find.text('Gửi lại'));
    await tester.pump();
    await tester.pump();

    expect(_repo.created.single.body, 'Xin trợ giúp');
    expect(find.text('Không thể kết nối máy chủ.'), findsNothing);
    expect(find.text('Xin trợ giúp'), findsOneWidget);
  });

  testWidgets('"Bỏ" xóa tin gửi lỗi mà không gửi gì', (tester) async {
    await _pump(tester);
    _repo.failNextSends.add('Lỗi mạng');

    await _type(tester, 'Tin lỗi');
    await _tapSend(tester);
    await tester.tap(find.text('Bỏ'));
    await tester.pump();

    expect(find.text('Tin lỗi'), findsNothing);
    expect(_repo.created, isEmpty);
  });

  testWidgets('ô trống thì không gửi và nhắc người dùng', (tester) async {
    await _pump(tester);

    await _tapSend(tester);

    expect(_repo.created, isEmpty);
    expect(
      find.text('Hãy nhập nội dung hoặc chọn ảnh để gửi.'),
      findsOneWidget,
    );
  });

  testWidgets('gửi nhanh hai tin liên tiếp chỉ mở MỘT phiếu', (tester) async {
    await _pump(tester);

    await _type(tester, 'Tin một');
    await _tapSend(tester);
    await _type(tester, 'Tin hai');
    await _tapSend(tester);
    await tester.pump();

    expect(_repo.created.map((c) => c.body), ['Tin một']);
    expect(_repo.sent.map((c) => c.body), ['Tin hai']);
  });

  testWidgets('đính kèm ảnh: gửi kèm đường dẫn và bỏ ảnh được', (tester) async {
    await _pump(tester, pickedImage: 'C:/tmp/bien_lai.jpg');

    await tester.tap(find.bySemanticsLabel('Đính kèm ảnh'));
    await tester.pump();
    await tester.pump();
    expect(find.bySemanticsLabel('Bỏ ảnh đính kèm'), findsOneWidget);

    await _type(tester, 'Biên lai đây');
    await _tapSend(tester);

    expect(_repo.created.single.attachment, 'C:/tmp/bien_lai.jpg');
    expect(find.bySemanticsLabel('Bỏ ảnh đính kèm'), findsNothing);
  });

  testWidgets('chỉ gửi ảnh không chữ vẫn được, kèm ghi chú ngắn', (
    tester,
  ) async {
    await _pump(tester, pickedImage: 'C:/tmp/a.jpg');

    await tester.tap(find.bySemanticsLabel('Đính kèm ảnh'));
    await tester.pump();
    await tester.pump();
    await _tapSend(tester);

    expect(_repo.created.single.body, 'Ảnh đính kèm');
  });

  testWidgets('tải lỗi: hiện lỗi và "Thử lại" tải lại được', (tester) async {
    await _pump(tester);
    _repo.loadError = const SupportException('Không thể kết nối máy chủ.');
    _container.invalidate(supportRepositoryProvider);
    // Dựng lại controller bằng cách đóng/mở tab.
    await tester.tap(find.text('Câu Hỏi FAQ'));
    await tester.pump();
    await tester.tap(find.text('Chat CSKH'));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.text('Không thể kết nối máy chủ.'), findsOneWidget);

    _repo.loadError = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Không thể kết nối máy chủ.'), findsNothing);
    expect(find.text('Ban Chăm Sóc Hội Viên'), findsOneWidget);
  });

  group('làm mới định kỳ', () {
    testWidgets('lấy tin mới của CSKH khi đang ở tab Chat', (tester) async {
      await _pump(tester, pollInterval: const Duration(seconds: 5));
      _repo
        ..openTicket = const SupportTicket(
          id: 't1',
          code: 'TK-7',
          status: SupportTicketStatus.open,
        )
        ..messages = [_msg('1', 'Chào CSKH', customer: true)];
      await _type(tester, 'x');
      await _tapSend(tester);
      final before = _repo.conversationCalls;

      _repo.messages = [
        ..._repo.messages,
        _msg('2', 'Chào bạn, mình hỗ trợ ngay'),
      ];
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      await tester.pump();

      expect(_repo.conversationCalls, greaterThan(before));
      expect(find.text('Chào bạn, mình hỗ trợ ngay'), findsOneWidget);
    });

    testWidgets('ngừng làm mới khi sang tab FAQ', (tester) async {
      await _pump(tester, pollInterval: const Duration(seconds: 5));
      await _type(tester, 'x');
      await _tapSend(tester);
      await tester.tap(find.text('Câu Hỏi FAQ'));
      await tester.pump();
      final before = _repo.conversationCalls;

      await tester.pump(const Duration(seconds: 30));

      expect(_repo.conversationCalls, before);
    });

    testWidgets('ngừng làm mới khi app xuống nền, chạy lại khi quay về', (
      tester,
    ) async {
      await _pump(tester, pollInterval: const Duration(seconds: 5));
      await _type(tester, 'x');
      await _tapSend(tester);
      final before = _repo.conversationCalls;

      _lifecycle(tester, background: true);
      await tester.pump(const Duration(seconds: 30));
      expect(_repo.conversationCalls, before);

      _lifecycle(tester, background: false);
      await tester.pump();
      await tester.pump();
      expect(_repo.conversationCalls, greaterThan(before));
    });

    testWidgets('phiếu đã giải quyết thì không làm mới nữa', (tester) async {
      await _pump(
        tester,
        pollInterval: const Duration(seconds: 5),
        seed: (repo) => repo
          ..openTicket = const SupportTicket(
            id: 't1',
            code: 'TK-1',
            status: SupportTicketStatus.resolved,
          )
          ..messages = [_msg('1', 'Đã xong nhé')],
      );
      final before = _repo.conversationCalls;

      await tester.pump(const Duration(seconds: 30));

      expect(_repo.conversationCalls, before);
    });

    testWidgets('không làm mới khi chưa có phiếu', (tester) async {
      await _pump(tester, pollInterval: const Duration(seconds: 5));
      final before = _repo.conversationCalls;

      await tester.pump(const Duration(seconds: 30));

      expect(_repo.conversationCalls, before);
    });
  });

  testWidgets(
    'nút AI nổi bị ẩn khi ở tab Chat và hiện lại khi sang FAQ/thoát',
    (tester) async {
      await _pump(tester);
      await tester.pump();
      bool hidden() => _container.read(aiChatLauncherSuppressionProvider) > 0;

      expect(hidden(), isTrue);

      await tester.tap(find.text('Câu Hỏi FAQ'));
      await tester.pump();
      await tester.pump();
      expect(hidden(), isFalse);

      await tester.tap(find.text('Chat CSKH'));
      await tester.pump();
      await tester.pump();
      expect(hidden(), isTrue);

      _router.go('/other');
      await tester.pumpAndSettle();
      expect(find.text('trang khác'), findsOneWidget);
      expect(hidden(), isFalse);
    },
  );

  group('FAQ', () {
    Future<void> openFaq(WidgetTester tester) async {
      await _pump(tester);
      await tester.tap(find.text('Câu Hỏi FAQ'));
      await tester.pump();
    }

    testWidgets('mở một câu thì câu đang mở tự đóng lại', (tester) async {
      await openFaq(tester);

      expect(find.textContaining('chạm "Nạp Xu / VIP"'), findsOneWidget);

      await tester.tap(find.text('Tôi quên mật khẩu thì làm thế nào?'));
      await tester.pumpAndSettle();

      expect(find.textContaining('chạm "Nạp Xu / VIP"'), findsNothing);
      expect(find.textContaining('chạm "Quên mật khẩu?"'), findsOneWidget);

      await tester.tap(find.text('Tôi quên mật khẩu thì làm thế nào?'));
      await tester.pumpAndSettle();
      expect(find.textContaining('chạm "Quên mật khẩu?"'), findsNothing);
    });

    testWidgets('liên hệ và chính sách mở đúng đường dẫn', (tester) async {
      await openFaq(tester);
      final list = find.byType(Scrollable).first;

      await tester.scrollUntilVisible(find.text('Zalo'), 300, scrollable: list);
      await tester.tap(find.text('Zalo'));
      await tester.pump();
      await tester.scrollUntilVisible(
        find.text('Điều khoản sử dụng'),
        300,
        scrollable: list,
      );
      await tester.tap(find.text('Điều khoản sử dụng'));
      await tester.pump();

      expect(_launcher.opened.map((u) => u.toString()), [
        'https://zalo.me/0896431745',
        'https://tuvicuatoi.com/phap-ly/dieu-khoan',
      ]);
    });
  });

  for (final width in [288.0, 360.0]) {
    testWidgets('không tràn ở ${width.toInt()}dp', (tester) async {
      await _pump(tester);
      tester.view.physicalSize = Size(width * 2, 800 * 2);
      _repo.messages = [_msg('1', 'Một tin khá dài ' * 12, customer: true)];
      await tester.pump();

      await tester.tap(find.text('Câu Hỏi FAQ'));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  }
}
