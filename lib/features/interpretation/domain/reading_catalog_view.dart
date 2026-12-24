import '../../horoscope/domain/chart_result.dart';
import 'interpretation_models.dart';

/// Nhãn hiển thị của 4 nhóm trong mục lục luận giải (TV-03).
extension InterpretationTabView on InterpretationTab {
  String get chipLabel => switch (this) {
    InterpretationTab.overview => 'Tổng Quan',
    InterpretationTab.palaces => '12 Cung',
    InterpretationTab.fortunes => 'Vận Hạn',
    InterpretationTab.guidance => 'Gợi Ý',
  };

  /// Tiêu đề mục (viết hoa) phía trên lưới thẻ của nhóm.
  String get heading => switch (this) {
    InterpretationTab.overview => 'TỔNG QUAN BẢN MỆNH',
    InterpretationTab.palaces => '12 CUNG',
    InterpretationTab.fortunes => 'VẬN HẠN THỜI GIAN',
    InterpretationTab.guidance => 'GỢI Ý ỨNG DỤNG',
  };
}

/// Tiến độ khai mở: số mục đã mở trên tổng số mục của danh mục.
class ReadingProgress {
  const ReadingProgress({required this.opened, required this.total});

  final int opened;
  final int total;

  double get fraction => total <= 0 ? 0 : (opened / total).clamp(0, 1);
  bool get isComplete => total > 0 && opened >= total;
}

/// Tên cung (như máy chủ trả trong `palaces[].name`) theo `sectionSlug`.
const palaceNameBySectionSlug = <String, String>{
  'cung_menh': 'MỆNH',
  'cung_phu_mau': 'PHỤ MẪU',
  'cung_phu_the': 'PHU THÊ',
  'cung_quan_loc': 'QUAN LỘC',
  'cung_tai_bach': 'TÀI BẠCH',
  'cung_tat_ach': 'TẬT ÁCH',
  'cung_dien_trach': 'ĐIỀN TRẠCH',
  'cung_tu_tuc': 'TỬ TỨC',
  'cung_phuc_duc': 'PHÚC ĐỨC',
  'cung_no_boc': 'NÔ BỘC',
  'cung_thien_di': 'THIÊN DI',
  'cung_huynh_de': 'HUYNH ĐỆ',
};

/// Danh sách nhãn chính tinh của từng cung, khoá theo `sectionSlug`, vd.
/// `cung_menh` → ["Vũ Khúc (M)", "Tham Lang (M)"]. Cung không có chính tinh
/// cho danh sách rỗng. Cung vắng trong dữ liệu lá số thì không có mục.
Map<String, List<String>> palaceStarChips(Map<String, dynamic> chartData) {
  if (chartData.isEmpty) return const {};
  final palaces = ChartResult.fromJson(chartData).palaces;
  if (palaces.isEmpty) return const {};
  final byName = {
    for (final palace in palaces) _normalizeName(palace.name): palace,
  };
  final chips = <String, List<String>>{};
  for (final entry in palaceNameBySectionSlug.entries) {
    final palace = byName[_normalizeName(entry.value)];
    if (palace != null) chips[entry.key] = starChips(palace);
  }
  return Map.unmodifiable(chips);
}

/// Dòng chính tinh của từng cung (xem [palaceStarChips]), vd.
/// "Vũ Khúc (M) · Tham Lang (M)"; cung không có chính tinh ghi
/// "Vô Chính Diệu".
Map<String, String> palaceStarLines(Map<String, dynamic> chartData) =>
    Map.unmodifiable({
      for (final entry in palaceStarChips(chartData).entries)
        entry.key: entry.value.isEmpty
            ? 'Vô Chính Diệu'
            : entry.value.join(' · '),
    });

List<String> starChips(ChartPalace palace) => palace.mainStars
    .where((star) => star.name.trim().isNotEmpty)
    .map(_starLabel)
    .toList(growable: false);

String _starLabel(ChartStar star) {
  final tag = star.tag.trim();
  final code = tag.isNotEmpty
      ? (tag.startsWith('(') ? tag : '($tag)')
      : _brightnessCode(star.brightness);
  return code.isEmpty ? star.name.trim() : '${star.name.trim()} $code';
}

String _brightnessCode(String brightness) {
  final first = brightness.trim().toLowerCase().split(RegExp(r'\s+')).first;
  final code = switch (first) {
    'miếu' => 'M',
    'vượng' => 'V',
    'đắc' => 'Đ',
    'bình' => 'B',
    'hãm' => 'H',
    _ => '',
  };
  return code.isEmpty ? '' : '($code)';
}

String _normalizeName(String name) =>
    name.trim().toUpperCase().replaceFirst(RegExp(r'^CUNG\s+'), '');

/// `sectionSlug` của mục luận giải ứng với một cung (tên như máy chủ trả),
/// hoặc `null` nếu không phải một trong 12 cung.
String? sectionSlugForPalace(String palaceName) {
  final wanted = _normalizeName(palaceName);
  for (final entry in palaceNameBySectionSlug.entries) {
    if (_normalizeName(entry.value) == wanted) return entry.key;
  }
  return null;
}
