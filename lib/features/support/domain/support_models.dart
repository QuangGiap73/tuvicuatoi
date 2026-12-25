import 'package:flutter/foundation.dart';

/// Trạng thái phiếu hỗ trợ theo máy chủ.
enum SupportTicketStatus {
  open,
  inProgress,
  waitingCustomer,
  resolved,
  closed;

  static SupportTicketStatus from(String? raw) => switch (raw?.toUpperCase()) {
    'IN_PROGRESS' => inProgress,
    'WAITING_CUSTOMER' => waitingCustomer,
    'RESOLVED' => resolved,
    'CLOSED' => closed,
    _ => open,
  };

  /// Phiếu đã xong: gửi tin mới sẽ mở phiếu khác.
  bool get isFinished => this == resolved || this == closed;
}

/// Phiếu hỗ trợ (chỉ giữ phần giao diện cần).
@immutable
class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.code,
    required this.status,
    this.unreadCount = 0,
    this.lastMessageAt,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) => SupportTicket(
    id: json['id']?.toString() ?? '',
    code: json['ticket_code']?.toString() ?? '',
    status: SupportTicketStatus.from(json['status']?.toString()),
    unreadCount: (json['unread_customer_count'] as num?)?.toInt() ?? 0,
    lastMessageAt: DateTime.tryParse(json['last_message_at']?.toString() ?? ''),
  );

  final String id;
  final String code;
  final SupportTicketStatus status;

  /// Số tin của nhân viên mà khách chưa đọc.
  final int unreadCount;
  final DateTime? lastMessageAt;
}

/// Một tin nhắn trong phiếu.
@immutable
class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.fromCustomer,
    required this.senderName,
    required this.body,
    required this.createdAt,
    this.attachmentUrl,
  });

  factory SupportMessage.fromJson(Map<String, dynamic> json) {
    final role = (json['sender_role']?.toString() ?? '').toLowerCase();
    final url = json['attachment_url']?.toString();
    return SupportMessage(
      id: json['id']?.toString() ?? '',
      // Máy chủ không liệt kê giá trị `sender_role`; coi các vai trò phía
      // khách là tin của mình, mọi vai trò còn lại là của đội hỗ trợ.
      fromCustomer: const {'customer', 'user', 'guest'}.contains(role),
      senderName: json['sender_display_name']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      attachmentUrl: url == null || url.isEmpty ? null : url,
    );
  }

  final String id;
  final bool fromCustomer;
  final String senderName;
  final String body;
  final DateTime createdAt;
  final String? attachmentUrl;
}

/// Kết quả một lần tải phiếu: phiếu + toàn bộ tin nhắn (cũ → mới).
@immutable
class SupportConversation {
  const SupportConversation({required this.ticket, required this.messages});

  final SupportTicket ticket;
  final List<SupportMessage> messages;
}

/// Lỗi gọi API hỗ trợ, đã là câu tiếng Việt cho người dùng.
class SupportException implements Exception {
  const SupportException(this.message);

  final String message;

  @override
  String toString() => message;
}
