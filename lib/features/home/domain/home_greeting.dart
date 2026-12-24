import '../../../core/birth/birth_profile.dart';
import '../../daily_fortune/domain/hour_branch.dart';

/// Tên gọi: từ cuối của họ tên ("Nguyễn Văn Tùng" → "Tùng").
String homeFirstName(String? fullName) {
  final parts = (fullName ?? '').trim().split(RegExp(r'\s+'));
  final last = parts.isEmpty ? '' : parts.last;
  return last.isEmpty ? 'bạn' : last;
}

/// Năm sinh từ chuỗi ISO (`1995-08-15`) hoặc `d/m/y`.
int? parseBirthYear(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final iso = DateTime.tryParse(raw.trim());
  if (iso != null) return iso.year;
  final parts = raw.split(RegExp(r'[/\-]'));
  if (parts.length != 3) return null;
  final year = int.tryParse(parts.last);
  return year != null && year > 1000 ? year : null;
}

/// Hai dòng chào của header Trang chủ.
class HomeGreeting {
  const HomeGreeting({
    required this.name,
    required this.line2,
    required this.isGuest,
  });

  final String name;

  /// "Tuyền Trung Thủy · Giờ Tỵ" hoặc chỉ "Giờ Tỵ" khi chưa có năm sinh.
  final String line2;
  final bool isGuest;

  factory HomeGreeting.from({
    required String? fullName,
    required String? birthDate,
    required HourBranch branch,
    required bool isGuest,
  }) {
    final year = parseBirthYear(birthDate);
    final hour = 'Giờ ${branch.label}';
    final line2 = year == null
        ? hour
        : '${BirthSummary.fromYear(year, BirthGender.male).napAm} · $hour';
    return HomeGreeting(
      name: isGuest ? 'bạn' : homeFirstName(fullName),
      line2: line2,
      isGuest: isGuest,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HomeGreeting &&
      other.name == name &&
      other.line2 == line2 &&
      other.isGuest == isGuest;

  @override
  int get hashCode => Object.hash(name, line2, isGuest);
}

/// 1250 → "1.250".
String formatCoins(int value) {
  final digits = value.abs().toString();
  final out = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
    out.write(digits[i]);
  }
  return out.toString();
}
