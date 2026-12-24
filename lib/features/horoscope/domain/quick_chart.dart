import '../../../core/birth/birth_profile.dart';
import 'saved_chart.dart';

/// Một dòng của "Đổi Nhanh Lá Số" (BS-07).
final class QuickChartEntry {
  const QuickChartEntry({
    required this.chart,
    required this.title,
    required this.subtitle,
    required this.initial,
    required this.isMain,
  });

  final SavedChart chart;
  final String title;

  /// "23/08/2004 · Giờ Mùi · Lá số chính".
  final String subtitle;

  /// Chữ cái đầu của tên gọi (từ cuối của họ tên), ví dụ "T" cho "Hoàng Tùng".
  final String initial;
  final bool isMain;
}

/// Dựng danh sách BS-07 từ kho lá số.
///
/// Máy chủ không có khái niệm "lá số chính", nên coi lá số trùng ngày sinh (và
/// giờ sinh nếu cả hai bên đều có) với hồ sơ bản mệnh của người dùng là lá số
/// chính và đưa lên đầu. Khi hồ sơ chưa khai ngày sinh thì không xác định
/// được, nhãn cuối dòng là giới tính của lá số.
List<QuickChartEntry> buildQuickChartEntries(
  List<SavedChart> charts, {
  BirthDate? profileDate,
  BirthHour? profileHour,
}) {
  final entries = [
    for (final chart in charts)
      _entry(chart, profileDate: profileDate, profileHour: profileHour),
  ];
  // sort() của Dart không ổn định nên tách hai nhóm để giữ thứ tự gốc.
  return List.unmodifiable([
    ...entries.where((e) => e.isMain),
    ...entries.where((e) => !e.isMain),
  ]);
}

QuickChartEntry _entry(
  SavedChart chart, {
  BirthDate? profileDate,
  BirthHour? profileHour,
}) {
  final date = BirthDate.tryParse(chart.solarDate);
  final hour = BirthHour.tryParse(chart.hourBranch);
  final isMain =
      profileDate != null &&
      date == profileDate &&
      (profileHour == null || hour == null || hour == profileHour);

  final hourText = hour != null
      ? 'Giờ ${hour.branch}'
      : (chart.hourBranch?.trim().isNotEmpty ?? false)
      ? 'Giờ ${chart.hourBranch!.replaceFirst(RegExp(r'^Giờ\s*', caseSensitive: false), '')}'
      : null;
  final tag = isMain
      ? 'Lá số chính'
      : profileDate != null
      ? 'Người thân'
      : BirthGender.tryParse(chart.gender)?.shortLabel;
  final subtitle = [
    date?.display ?? (chart.solarDate.isEmpty ? null : chart.solarDate),
    hourText,
    tag,
  ].whereType<String>().join(' · ');

  // Khi lưu, app đặt tên "Lá Số <họ tên> <năm sinh>"; BS-07 chỉ hiện họ tên.
  final title = chart.displayName
      .replaceFirst(RegExp(r'\s+(18|19|20)\d{2}$'), '')
      .trim();
  final words = title.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return QuickChartEntry(
    chart: chart,
    title: title,
    subtitle: subtitle,
    initial: words.isEmpty ? '?' : words.last.substring(0, 1).toUpperCase(),
    isMain: isMain,
  );
}
