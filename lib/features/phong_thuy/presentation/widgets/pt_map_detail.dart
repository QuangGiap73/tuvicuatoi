import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_analysis.dart';
import '../../domain/pt_grid_guidance.dart';
import '../../domain/pt_map_texts.dart';

/// Khối chi tiết của ô đang chọn, ngay dưới bản đồ (như bản web trên điện
/// thoại). Phổ thông: "Nên bố trí" + "Độ hợp tuổi". Chuyên sâu: Lạc Thư, ba
/// sao Sơn / Vận / Hướng, Lưu niên và Bát Trạch.
class PtMapDetail extends StatelessWidget {
  const PtMapDetail({
    required this.analysis,
    required this.palace,
    required this.researcher,
    super.key,
  });

  final PtAnalysis analysis;

  /// Tên cung đang xem.
  final String palace;
  final bool researcher;

  @override
  Widget build(BuildContext context) {
    final stars = analysis.huyenKhong.palaces[palace];
    if (stars == null) return const SizedBox.shrink();
    final center = palace == 'Trung';
    final duNien = center ? null : analysis.cungPhi?.duNienByPalace[palace];
    final guidance = ptGridGuidance(stars, analysis.huyenKhong.van);
    final suffix = stars.isFacing
        ? (researcher ? ' — Hướng nhà' : ' — Mặt tiền nhà')
        : stars.isSitting
        ? (researcher ? ' — Tọa hậu' : ' — Lưng nhà')
        : '';
    final title = center
        ? (researcher ? 'Trung cung (Tâm điểm nhà)' : 'Giữa nhà (Tâm điểm nhà)')
        : researcher
        ? '${stars.direction} · Cung $palace'
        : 'Phía ${stars.direction}';

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        key: const ValueKey('pt-map-detail'),
        padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
        decoration: const BoxDecoration(
          color: Color(0xFFFAF3E3),
          border: Border(
            top: BorderSide(color: HeritageColors.crimson, width: 2),
            bottom: BorderSide(color: Color(0xFFD8C299)),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Nhãn góc đứng cùng hàng tiêu đề; chữ lớn thì xuống dòng.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 2,
              children: [
                Text(
                  '$title$suffix',
                  style: HeritageText.serif(
                    size: 14,
                    weight: 700,
                    color: HeritageColors.crimson,
                  ),
                ),
                if (!researcher)
                  Text(
                    guidance.badge,
                    style: HeritageText.sans(
                      size: 10.5,
                      weight: 700,
                      color: HeritageColors.inkLabel,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            if (researcher)
              ..._researcher(stars, duNien)
            else
              ..._friendly(guidance, duNien),
          ],
        ),
      ),
    );
  }

  List<Widget> _friendly(PtGridGuidance g, PtDuNien? duNien) {
    final good = [
      for (final d in analysis.cungPhi?.goodDirections ?? const <PtDuNien>[])
        d.direction,
    ];
    return [
      _Labeled('Nên bố trí:', g.advice),
      if (duNien != null) ...[
        const SizedBox(height: 6),
        _Labeled(
          'Độ hợp tuổi:',
          duNien.isAuspicious ? ptAgeGoodDesc : ptAgeOtherDesc(good),
        ),
      ],
    ];
  }

  List<Widget> _researcher(PtPalaceStars stars, PtDuNien? duNien) {
    final year = analysis.luuNien.solarYear;
    final annual = stars.annualStar;
    return [
      Text(
        'Lạc Thư #${stars.palaceNumber} · Ngũ hành ${stars.element}',
        style: HeritageText.sans(size: 11, color: HeritageColors.inkMuted),
      ),
      const SizedBox(height: 8),
      DecoratedBox(
        decoration: const BoxDecoration(
          border: Border.symmetric(
            horizontal: BorderSide(color: Color(0xFFD8C299)),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              _StarColumn('Sơn tinh', stars.shanStar, stars.shanStatus.label),
              _StarColumn(
                'Vận tinh',
                stars.vanStar,
                ptStarElement(stars.vanStar),
              ),
              _StarColumn(
                'Hướng tinh',
                stars.xiangStar,
                stars.xiangStatus.label,
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      if (annual != null)
        _Labeled(
          'Lưu niên $year:',
          'Sao $annual (${ptStarLongNames[annual] ?? ''})',
        ),
      if (duNien != null) _Labeled('Bát Trạch:', duNien.name),
    ];
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled(this.label, this.text);

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$label ',
          style: HeritageText.sans(
            size: 12,
            weight: 700,
            color: HeritageColors.inkLabel,
            height: 1.55,
          ),
        ),
        TextSpan(text: text, style: HeritageText.sans(size: 12, height: 1.55)),
      ],
    ),
  );
}

class _StarColumn extends StatelessWidget {
  const _StarColumn(this.title, this.star, this.note);

  final String title;
  final int star;
  final String note;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          title,
          style: HeritageText.sans(size: 10, color: HeritageColors.inkMuted),
        ),
        Text(
          '$star',
          style: HeritageText.serif(
            size: 16,
            weight: 700,
            color: HeritageColors.crimson,
          ),
        ),
        Text(
          note,
          textAlign: TextAlign.center,
          style: HeritageText.sans(size: 10, color: HeritageColors.inkMuted),
        ),
      ],
    ),
  );
}
