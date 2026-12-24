import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/ai_chat/domain/ai_chat_message.dart';
import 'package:tuvicuatoi/features/ai_chat/domain/ai_quota.dart';

void main() {
  test('còn lượt miễn phí: ghi "Còn N/M"', () {
    const quota = AiQuota(remaining: 2, limit: 3);
    expect(quota.hasFreeQuestion, isTrue);
    expect(quota.label(100), 'Còn 2/3 lượt hỏi miễn phí hôm nay');
  });

  test('hết lượt: báo giá mỗi câu hỏi theo bảng giá máy chủ', () {
    const quota = AiQuota(remaining: 0, limit: 3);
    expect(quota.hasFreeQuestion, isFalse);
    expect(quota.label(150), 'Hết lượt miễn phí · 150 Xu mỗi câu hỏi');
  });

  test('không giới hạn luôn được coi là còn lượt', () {
    const quota = AiQuota(remaining: 0, limit: 3, unlimited: true);
    expect(quota.hasFreeQuestion, isTrue);
    expect(quota.label(100), 'Hỏi AI không giới hạn');
  });

  test('chưa biết hạn mức: để máy chủ quyết định, không chặn người dùng', () {
    const quota = AiQuota();
    expect(quota.hasFreeQuestion, isTrue);
    expect(quota, const AiQuota());
  });

  test('429 RATE_LIMIT_EXCEEDED được nhận diện', () {
    final failure = AiChatFailureDetails.fromJson(const {
      'success': false,
      'error': 'Bạn hỏi quá nhanh.',
      'code': 'RATE_LIMIT_EXCEEDED',
    });
    expect(failure.isRateLimited, isTrue);
    expect(failure.isInsufficientCoins, isFalse);
    expect(failure.message, 'Bạn hỏi quá nhanh.');
  });

  test('429 không kèm lời nhắn vẫn có câu báo dễ hiểu', () {
    final failure = AiChatFailureDetails.fromJson(const {
      'code': 'RATE_LIMIT_EXCEEDED',
    });
    expect(failure.message, isNotEmpty);
  });
}
