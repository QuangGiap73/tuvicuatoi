import 'fortune_hour.dart';
import 'hour_branch.dart';
import '../../../core/birth/lunar_date.dart';
import 'personal_fortune.dart';

/// Hai chế độ của màn Lịch Ngày.
enum DailyTab {
  personal('Vận Cá Nhân'),
  calendar('Lịch Vạn Niên');

  const DailyTab(this.label);
  final String label;
}

const _weekdayLong = [
  'Thứ Hai',
  'Thứ Ba',
  'Thứ Tư',
  'Thứ Năm',
  'Thứ Sáu',
  'Thứ Bảy',
  'Chủ Nhật',
];
const _weekdayShort = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

String weekdayLong(DateTime date) => _weekdayLong[date.weekday - 1];
String weekdayShort(DateTime date) => _weekdayShort[date.weekday - 1];

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// Bảy ngày (Thứ Hai → Chủ Nhật) của tuần chứa [date].
List<DateTime> weekOf(DateTime date) {
  final monday = DateTime(date.year, date.month, date.day - (date.weekday - 1));
  return List.generate(
    7,
    (i) => DateTime(monday.year, monday.month, monday.day + i),
    growable: false,
  );
}

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// "Thứ Hai · 21/12/2026 (13/11 Bính Ngọ)".
String dailySubtitle(DateTime date) {
  final lunar = LunarDate.fromSolar(date);
  final dd = date.day.toString().padLeft(2, '0');
  final mm = date.month.toString().padLeft(2, '0');
  return '${weekdayLong(date)} · $dd/$mm/${date.year} '
      '(${lunar.short}${lunar.isLeapMonth ? ' nhuận' : ''} ${lunar.yearCanChi})';
}

/// "Tý · 23–01".
String hourTileLabel(FortuneHour hour) {
  final branch = HourBranch.tryParse(hour.branch);
  if (branch == null) return '${hour.branch} · ${hour.time}';
  String hh(int h) => h.toString().padLeft(2, '0');
  return '${branch.label} · ${hh(branch.startHour)}–${hh(branch.endHour)}';
}

/// Rút gọn nhãn tương hợp để vừa ô giờ: "Tam Hợp tuổi Mùi" → "Tam Hợp Mùi".
String compactAffinity(String label) =>
    label.replaceAll(RegExp(r'\s+tuổi\s+', caseSensitive: false), ' ').trim();

/// Một thẻ lời khuyên trong tab Vận Cá Nhân.
enum DailyAspect {
  career('Công Việc', false),
  wealth('Tài Lộc', true),
  love('Tình Cảm', true),
  health('Sức Khỏe', false);

  const DailyAspect(this.title, this.dark);
  final String title;

  /// Thẻ gỗ gụ (true) hay lụa ngà (false); xen kẽ kiểu bàn cờ như thiết kế.
  final bool dark;

  String advice(PersonalFortune p) => switch (this) {
    career => p.careerAdvice,
    wealth => p.wealthAdvice,
    love => p.loveAdvice,
    health => p.healthAdvice,
  };
}

/// Các thẻ lời khuyên có nội dung; thẻ rỗng bị bỏ thay vì hiện khung trống.
List<(DailyAspect, String)> aspectsOf(PersonalFortune personal) => [
  for (final aspect in DailyAspect.values)
    if (aspect.advice(personal).trim().isNotEmpty)
      (aspect, aspect.advice(personal).trim()),
];

/// Tứ Hóa của ngày theo thứ tự Lộc – Quyền – Khoa – Kỵ.
List<(String, MutagenStar)> mutagensOf(PersonalFortune personal) {
  const labels = {
    'loc': 'Hóa Lộc',
    'quyen': 'Hóa Quyền',
    'khoa': 'Hóa Khoa',
    'ky': 'Hóa Kỵ',
  };
  return [
    for (final entry in labels.entries)
      if (personal.mutagenStars[entry.key] case final star?)
        (entry.value, star),
  ];
}

/// Dòng tiêu đề của thẻ vận khí: ưu tiên Hóa Lộc (hạng đã nằm ở dòng nhãn
/// phía trên), nếu không có thì hạng, rồi quan hệ địa chi của ngày.
String fortuneHeadline(PersonalFortune personal) {
  final loc = personal.mutagenStars['loc'];
  if (loc != null && loc.star.isNotEmpty) {
    final where = loc.palace.isEmpty ? '' : ' chiếu ${loc.palace}';
    return 'Hóa Lộc ${loc.star}$where';
  }
  final rating = personal.overallRating.trim();
  if (rating.isNotEmpty) return rating;
  return personal.branchRelationType;
}

/// Gợi ý màu chữ (sáng, đọc được trên nền gỗ gụ) cho tên màu hợp của ngày.
/// Trả về `null` khi không nhận ra, lúc đó dùng màu vàng mặc định.
int? luckyColorArgb(String name) {
  final text = name.toLowerCase();
  bool has(String word) => text.contains(word);
  if (has('lam') || has('dương') || has('biển')) return 0xFF9FD1FF;
  if (has('lá') || has('lục') || has('xanh')) return 0xFF9BE3A6;
  if (has('đỏ') || has('hồng')) return 0xFFFF9E8F;
  if (has('vàng') || has('cam') || has('nâu')) return 0xFFF6D98B;
  if (has('trắng') || has('bạc') || has('ghi')) return 0xFFFFF9EC;
  if (has('đen') || has('tím')) return 0xFFC9C3E6;
  return null;
}
