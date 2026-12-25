import 'support_models.dart';

/// Giờ hiển thị của tin nhắn: hôm nay chỉ "09:10", ngày khác "21/12 09:10".
String formatSupportTime(DateTime time, {DateTime? now}) {
  final local = time.toLocal();
  final today = (now ?? DateTime.now()).toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  final clock = '${two(local.hour)}:${two(local.minute)}';
  final sameDay =
      local.year == today.year &&
      local.month == today.month &&
      local.day == today.day;
  return sameDay ? clock : '${two(local.day)}/${two(local.month)} $clock';
}

/// Dòng trạng thái dưới tên đội hỗ trợ; chưa có phiếu thì lời mời nhắn tin.
String supportStatusLine(SupportTicket? ticket) {
  if (ticket == null) {
    return 'Gửi tin nhắn hoặc ảnh lỗi, đội ngũ sẽ phản hồi tại đây.';
  }
  final label = switch (ticket.status) {
    SupportTicketStatus.open => 'Đã tiếp nhận',
    SupportTicketStatus.inProgress => 'Đang xử lý',
    SupportTicketStatus.waitingCustomer => 'Đang chờ bạn phản hồi',
    SupportTicketStatus.resolved => 'Đã giải quyết',
    SupportTicketStatus.closed => 'Đã đóng',
  };
  return ticket.code.isEmpty ? label : 'Phiếu ${ticket.code} · $label';
}
