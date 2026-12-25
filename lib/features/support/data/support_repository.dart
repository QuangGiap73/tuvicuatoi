import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_provider.dart';
import '../../../core/network/v1_session.dart';
import '../../auth/presentation/providers/v1_session_provider.dart';
import '../domain/support_models.dart';

/// API hỗ trợ `/v1/support/*`.
///
/// JWT lấy từ [V1Session] dùng chung; repository được tạo lại khi đổi tài
/// khoản nên JWT không lẫn giữa các user.
class SupportRepository {
  SupportRepository(Dio dio, {V1Session? session, DateTime Function()? clock})
    : _dio = dio,
      _session = session ?? V1Session(dio, clock: clock);

  final Dio _dio;
  final V1Session _session;

  /// Gọi `/v1/support/...` kèm JWT; gặp 401 thì đổi JWT mới và thử lại một lần.
  Future<Map<String, dynamic>> _call(
    String method,
    String path, {
    Future<Object?> Function()? data,
  }) async {
    try {
      return await _session.run((jwt) async {
        final response = await _dio.request<Object?>(
          '/v1/support$path',
          data: data == null ? null : await data(),
          options: Options(
            method: method,
            headers: {'Authorization': 'Bearer $jwt'},
          ),
        );
        final body = response.data;
        if (body is Map) return Map<String, dynamic>.from(body);
        throw const SupportException('Máy chủ trả dữ liệu không hợp lệ.');
      });
    } on SessionExpiredException catch (error) {
      throw SupportException(error.message);
    } on DioException catch (error) {
      throw SupportException(_messageOf(error));
    }
  }

  static String _messageOf(DioException error) {
    final data = error.response?.data;
    if (data is Map) {
      for (final key in const ['message', 'error', 'detail']) {
        final value = data[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
      }
    }
    if (error.response?.statusCode == 413) {
      return 'Ảnh vượt quá dung lượng máy chủ cho phép.';
    }
    return error.userMessage;
  }

  /// Phiếu còn đang xử lý gần nhất của tài khoản (không có thì `null`).
  Future<SupportTicket?> latestOpenTicket() async {
    final body = await _call('GET', '/tickets');
    final items = body['items'];
    if (items is! List) return null;
    final tickets =
        items
            .whereType<Map>()
            .map((e) => SupportTicket.fromJson(Map<String, dynamic>.from(e)))
            .where((t) => t.id.isNotEmpty && !t.status.isFinished)
            .toList()
          ..sort(
            (a, b) => (b.lastMessageAt ?? DateTime(0)).compareTo(
              a.lastMessageAt ?? DateTime(0),
            ),
          );
    return tickets.isEmpty ? null : tickets.first;
  }

  /// Chi tiết phiếu kèm toàn bộ tin nhắn, xếp cũ → mới.
  Future<SupportConversation> conversation(String ticketId) async {
    final body = await _call('GET', '/tickets/$ticketId');
    final ticket = body['ticket'];
    if (ticket is! Map) {
      throw const SupportException('Không tải được cuộc trò chuyện.');
    }
    final raw = body['messages'];
    final messages = raw is List
        ? raw
              .whereType<Map>()
              .map((e) => SupportMessage.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : <SupportMessage>[];
    messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return SupportConversation(
      ticket: SupportTicket.fromJson(Map<String, dynamic>.from(ticket)),
      messages: messages,
    );
  }

  /// Mở phiếu mới với tin đầu tiên; trả về mã phiếu để tải lại cuộc trò chuyện.
  Future<String> createTicket({
    required String message,
    String? attachmentPath,
  }) async {
    final body = await _call(
      'POST',
      '/tickets',
      data: () async => _form(message, attachmentPath),
    );
    final id = (body['ticket'] as Map?)?['id']?.toString();
    if (id == null || id.isEmpty) {
      throw const SupportException('Không gửi được tin nhắn. Hãy thử lại.');
    }
    return id;
  }

  Future<SupportMessage> sendMessage(
    String ticketId, {
    required String message,
    String? attachmentPath,
  }) async {
    final body = await _call(
      'POST',
      '/tickets/$ticketId/messages',
      data: () async => _form(message, attachmentPath),
    );
    final sent = body['message'];
    if (sent is! Map) {
      throw const SupportException('Không gửi được tin nhắn. Hãy thử lại.');
    }
    return SupportMessage.fromJson(Map<String, dynamic>.from(sent));
  }

  Future<FormData> _form(String message, String? attachmentPath) async {
    // Không gửi `source_ecosystem`: máy chủ không công bố các giá trị hợp lệ.
    final fields = <String, dynamic>{'message': message};
    if (attachmentPath != null) {
      fields['attachment'] = await MultipartFile.fromFile(
        attachmentPath,
        filename: attachmentPath.split(RegExp(r'[/\\]')).last,
      );
    }
    return FormData.fromMap(fields);
  }
}

final supportRepositoryProvider = Provider<SupportRepository>((ref) {
  return SupportRepository(
    ref.watch(dioProvider),
    session: ref.watch(v1SessionProvider),
  );
});
