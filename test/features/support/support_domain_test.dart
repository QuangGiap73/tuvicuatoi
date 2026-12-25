import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/support/domain/faq_items.dart';
import 'package:tuvicuatoi/features/support/domain/support_format.dart';
import 'package:tuvicuatoi/features/support/domain/support_models.dart';

void main() {
  test('formatSupportTime: hôm nay chỉ giờ, ngày khác thêm ngày/tháng', () {
    final now = DateTime(2026, 12, 24, 15);
    expect(formatSupportTime(DateTime(2026, 12, 24, 9, 5), now: now), '09:05');
    expect(
      formatSupportTime(DateTime(2026, 12, 21, 21, 30), now: now),
      '21/12 21:30',
    );
  });

  test('supportStatusLine theo trạng thái phiếu', () {
    expect(supportStatusLine(null), contains('phản hồi tại đây'));
    expect(
      supportStatusLine(
        const SupportTicket(
          id: '1',
          code: 'TK-1',
          status: SupportTicketStatus.inProgress,
        ),
      ),
      'Phiếu TK-1 · Đang xử lý',
    );
    expect(
      supportStatusLine(
        const SupportTicket(
          id: '1',
          code: '',
          status: SupportTicketStatus.waitingCustomer,
        ),
      ),
      'Đang chờ bạn phản hồi',
    );
  });

  test(
    'trạng thái lạ hoặc thiếu coi như mới mở; chỉ resolved/closed là xong',
    () {
      expect(SupportTicketStatus.from(null), SupportTicketStatus.open);
      expect(SupportTicketStatus.from('???'), SupportTicketStatus.open);
      expect(SupportTicketStatus.from('resolved').isFinished, isTrue);
      expect(SupportTicketStatus.from('CLOSED').isFinished, isTrue);
      expect(SupportTicketStatus.from('IN_PROGRESS').isFinished, isFalse);
    },
  );

  test('vai trò staff/admin/system là tin của đội hỗ trợ', () {
    bool fromCustomer(String role) => SupportMessage.fromJson({
      'id': '1',
      'sender_role': role,
      'created_at': '2026-12-01T10:00:00Z',
    }).fromCustomer;
    expect(fromCustomer('customer'), isTrue);
    expect(fromCustomer('USER'), isTrue);
    expect(fromCustomer('staff'), isFalse);
    expect(fromCustomer('admin'), isFalse);
    expect(fromCustomer('system'), isFalse);
  });

  test('FAQ có nội dung và không trùng câu hỏi', () {
    expect(faqItems, isNotEmpty);
    expect({for (final i in faqItems) i.question}.length, faqItems.length);
    for (final item in faqItems) {
      expect(item.answer.trim(), isNotEmpty);
    }
  });
}
