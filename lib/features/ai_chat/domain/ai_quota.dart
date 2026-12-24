import '../../auth/domain/auth_user.dart';

/// Hạn mức hỏi AI của tài khoản, lấy từ các trường máy chủ trả về
/// (`dailyAiQuestionsLeft`, `aiDailyLimit`, `hasUnlimitedAi`). Có `==` để
/// `select` chỉ dựng lại khi con số thực sự đổi.
class AiQuota {
  const AiQuota({this.remaining, this.limit, this.unlimited = false});

  factory AiQuota.fromUser(AuthUser? user) {
    if (user == null) return const AiQuota();
    final limit = user.aiDailyLimit ?? user.maxAiQuestions;
    final used = user.dailyQuestionsUsed;
    final remaining =
        user.dailyAiQuestionsLeft ??
        (limit != null && used != null ? (limit - used).clamp(0, limit) : null);
    return AiQuota(
      remaining: remaining,
      limit: limit,
      unlimited: user.hasUnlimitedAi,
    );
  }

  final int? remaining;
  final int? limit;
  final bool unlimited;

  /// Còn lượt miễn phí (hoặc không giới hạn): câu hỏi tiếp theo không tốn Xu.
  /// Chưa biết hạn mức thì coi là còn, để máy chủ quyết định.
  bool get hasFreeQuestion => unlimited || (remaining ?? 1) > 0;

  /// Dòng ghi chú dưới khung nhập; [cost] là số Xu mỗi câu khi hết lượt.
  String label(int cost) {
    if (unlimited) return 'Hỏi AI không giới hạn';
    final left = remaining;
    if (left == null) return 'Mỗi câu hỏi có thể dùng Xu khi hết lượt miễn phí';
    final max = limit;
    if (left > 0) {
      return max == null
          ? 'Còn $left lượt hỏi miễn phí hôm nay'
          : 'Còn $left/$max lượt hỏi miễn phí hôm nay';
    }
    return 'Hết lượt miễn phí · $cost Xu mỗi câu hỏi';
  }

  @override
  bool operator ==(Object other) =>
      other is AiQuota &&
      other.remaining == remaining &&
      other.limit == limit &&
      other.unlimited == unlimited;

  @override
  int get hashCode => Object.hash(remaining, limit, unlimited);
}
