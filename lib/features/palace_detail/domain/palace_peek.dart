import '../../horoscope/domain/chart_result.dart';
import '../../interpretation/domain/reading_catalog_view.dart';

/// Một dòng "Nhãn · giá trị" của bảng Soi cung.
class PeekRow {
  const PeekRow(this.label, this.value, {this.bold = true});

  final String label;
  final String value;

  /// In đậm nhãn (Chính tinh, Cát tinh...). Dòng quan hệ cung để nhãn thường.
  final bool bold;

  @override
  bool operator ==(Object other) =>
      other is PeekRow &&
      other.label == label &&
      other.value == value &&
      other.bold == bold;

  @override
  int get hashCode => Object.hash(label, value, bold);
}

/// Nội dung bảng "Soi cung" (BS-02), tính thuần từ lá số: không có dữ liệu
/// thì bỏ dòng đó chứ không bịa (vd. Tuần/Triệt, sao Lưu chưa có trong dữ liệu).
class PalacePeek {
  const PalacePeek({
    required this.title,
    required this.subtitle,
    required this.heading,
    required this.facts,
    required this.stars,
    required this.relations,
  });

  /// "Soi cung TÀI BẠCH".
  final String title;

  /// "THIÊN BÀN LƯU NIÊN 2026".
  final String subtitle;

  /// "TÀI BẠCH · Quý Dậu · Kim".
  final String heading;

  /// Đại hạn, tháng hạn, tuổi tiểu hạn.
  final List<String> facts;

  /// Chính tinh, Cát tinh, Hung tinh.
  final List<PeekRow> stars;

  /// Tam hợp, Xung chiếu, Nhị hợp.
  final List<PeekRow> relations;

  static PalacePeek of(ChartResult chart, ChartPalace palace) {
    final name = palace.name.trim().toUpperCase();
    return PalacePeek(
      title: 'Soi cung $name',
      subtitle: _subtitle(chart),
      heading: [
        name,
        palace.canChi.trim(),
        palace.element.trim(),
      ].where((part) => part.isNotEmpty).join(' · '),
      facts: _facts(palace),
      stars: _stars(palace),
      relations: _relations(chart, palace),
    );
  }

  static String _subtitle(ChartResult chart) {
    final year = RegExp(
      r'\b(?:19|20)\d{2}\b',
    ).firstMatch(chart.namXem)?.group(0);
    return year == null ? 'THIÊN BÀN LÁ SỐ' : 'THIÊN BÀN LƯU NIÊN $year';
  }

  static List<String> _facts(ChartPalace palace) {
    final facts = <String>[];
    final age = palace.daiHanAge;
    final sinh = palace.vongTrangSinh.trim();
    if (age != null) {
      facts.add(
        'Đại hạn $age–${age + 9} tuổi${sinh.isEmpty ? '' : ' · $sinh'}',
      );
    } else if (sinh.isNotEmpty) {
      facts.add('Tràng Sinh · $sinh');
    }
    if (palace.thangHan.trim().isNotEmpty) {
      facts.add('Tháng hạn · ${palace.thangHan.trim()}');
    }
    if (palace.tieuHanAges.isNotEmpty) {
      facts.add('Tuổi tiểu hạn · ${palace.tieuHanAges.join(', ')}');
    }
    return facts;
  }

  static List<PeekRow> _stars(ChartPalace palace) {
    final main = starChips(palace);
    String join(List<String> values) => values
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .join(', ');
    final lucky = join(palace.luckyStars);
    final bad = join(palace.badStars);
    return [
      PeekRow('Chính tinh', main.isEmpty ? 'Vô Chính Diệu' : main.join(', ')),
      if (lucky.isNotEmpty) PeekRow('Cát tinh', lucky),
      if (bad.isNotEmpty) PeekRow('Hung tinh', bad),
    ];
  }

  static const _branches = [
    'Tý', 'Sửu', 'Dần', 'Mão', 'Thìn', 'Tỵ', //
    'Ngọ', 'Mùi', 'Thân', 'Dậu', 'Tuất', 'Hợi',
  ];

  /// Tam hợp: các chi cách nhau 4 (Thân-Tý-Thìn, Dần-Ngọ-Tuất...).
  /// Xung chiếu: đối cung (cách 6). Nhị hợp (lục hợp): Tý-Sửu, Dần-Hợi,
  /// Mão-Tuất, Thìn-Dậu, Tỵ-Thân, Ngọ-Mùi.
  static List<PeekRow> _relations(ChartResult chart, ChartPalace palace) {
    final index = _branches.indexOf(palace.branch.trim());
    if (index < 0) return const [];
    String? nameAt(int branchIndex) {
      final branch = _branches[branchIndex % 12];
      for (final other in chart.palaces) {
        if (other.branch.trim() == branch && other.name.trim().isNotEmpty) {
          return other.name.trim().toUpperCase();
        }
      }
      return null;
    }

    final triad = [nameAt(index + 8), nameAt(index + 4)].nonNulls.toList();
    final opposite = nameAt(index + 6);
    // Lục hợp: tổng hai chỉ số (Tý=0) luôn bằng 1 theo modulo 12.
    final harmony = nameAt((13 - index) % 12);
    return [
      if (triad.isNotEmpty) PeekRow('Tam hợp', triad.join(' và '), bold: false),
      if (opposite != null) PeekRow('Xung chiếu', opposite, bold: false),
      if (harmony != null) PeekRow('Nhị hợp', harmony, bold: false),
    ];
  }
}
