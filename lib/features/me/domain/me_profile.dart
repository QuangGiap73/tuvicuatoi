import '../../auth/domain/auth_user.dart';

/// Phần thông tin hồ sơ mà thẻ "Ví & Tôi" cần. Là record nên so sánh theo giá
/// trị: provider chỉ báo đổi (và dựng lại UI) khi một trường thực sự đổi.
typedef MeProfile = ({
  String name,
  String email,
  String? avatarUrl,
  bool isPremium,
  String badge,
});

MeProfile meProfileOf(AuthUser user) => (
  name: meDisplayName(user),
  email: user.email,
  avatarUrl: user.avatarUrl,
  isPremium: user.isPremium,
  badge: meBadgeLabel(user),
);

/// Tên hiển thị: ưu tiên họ tên, không có thì tên hiển thị, rồi phần trước @
/// của email.
String meDisplayName(AuthUser user) {
  for (final candidate in [user.fullName, user.displayName]) {
    final value = candidate?.trim();
    if (value != null && value.isNotEmpty) return value;
  }
  final at = user.email.indexOf('@');
  return at > 0 ? user.email.substring(0, at) : 'Thành viên';
}

/// "Hội Viên Cao Cấp" cho tài khoản trả phí (kèm tên gói nếu ngắn), "Thành
/// Viên" cho tài khoản thường.
String meBadgeLabel(AuthUser user) {
  if (!user.isPremium) return 'Thành Viên';
  final name = user.packageName?.trim();
  if (name != null && name.isNotEmpty && name.length <= 18) return name;
  return 'Hội Viên Cao Cấp';
}

/// Chữ cái đầu để làm avatar dự phòng.
String? meInitial(String name) {
  final trimmed = name.trim();
  return trimmed.isEmpty
      ? null
      : String.fromCharCode(trimmed.runes.first).toUpperCase();
}
