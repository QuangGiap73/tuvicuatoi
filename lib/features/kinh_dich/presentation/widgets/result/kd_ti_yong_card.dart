import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/hexagram_glyph.dart';
import '../../../domain/kd_ti_yong.dart';
import '../../../domain/kd_trigram.dart';
import 'kd_element_color.dart';
import 'kd_section_label.dart';
import 'kd_ti_yong_stage_tile.dart';

/// Thẻ Thể – Dụng (Mai Hoa) ở tab "Lời quẻ": Thể là quái không có hào động
/// (bản thân), Dụng là quái có hào động (sự việc), rồi quan hệ ngũ hành giữa
/// hai bên qua bốn giai đoạn đầu sự → giữa chừng → kết cục. Dữ liệu do máy chủ
/// tính, app chỉ trình bày. Chỉ dựng khi [KdTiYong.canShow].
class KdTiYongCard extends StatelessWidget {
  const KdTiYongCard({required this.tiYong, super.key});

  final KdTiYong tiYong;

  @override
  Widget build(BuildContext context) {
    final journey = tiYong.journey;
    return HeritageFrame(
      fillWidth: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Thể là quái không có hào động, đại diện cho bạn. Dụng là quái có '
            'hào động, đại diện cho sự việc. Xem hành của hai bên sinh khắc ra '
            'sao ở từng giai đoạn.',
            style: HeritageText.sans(
              size: 12.5,
              color: HeritageColors.inkLabel,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 12),
          _Roles(tiYong: tiYong),
          const SizedBox(height: 14),
          const KdSectionLabel('CÁC GIAI ĐOẠN'),
          for (final stage in tiYong.stages) ...[
            const SizedBox(height: 10),
            KdTiYongStageTile(stage: stage),
          ],
          if (journey.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              journey,
              style: HeritageText.serif(
                size: 14,
                weight: 500,
                color: HeritageColors.ink,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Roles extends StatelessWidget {
  const _Roles({required this.tiYong});

  final KdTiYong tiYong;

  @override
  Widget build(BuildContext context) {
    final ti = _Role(
      label: 'THỂ',
      trigram: tiYong.tiTrigram!,
      element: tiYong.tiElement,
      strength: tiYong.tiStrength,
    );
    final yong = _Role(
      label: 'DỤNG',
      trigram: tiYong.yongTrigram!,
      element: tiYong.yongElement,
      strength: tiYong.yongStrength,
    );
    final bigText = MediaQuery.textScalerOf(context).scale(12) / 12 > 1.15;
    return LayoutBuilder(
      builder: (context, box) {
        // Hai ô cạnh nhau nếu đủ rộng, không thì xếp dọc.
        if (bigText || box.maxWidth < 250) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [ti, const SizedBox(height: 8), yong],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ti),
              const SizedBox(width: 8),
              Expanded(child: yong),
            ],
          ),
        );
      },
    );
  }
}

class _Role extends StatelessWidget {
  const _Role({
    required this.label,
    required this.trigram,
    required this.element,
    required this.strength,
  });

  final String label;
  final KdTrigram trigram;
  final String element;
  final String strength;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      label:
          '$label: quái ${trigram.name}, hành $element'
          '${strength.isEmpty ? '' : ', $strength'}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .35),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: HeritageColors.gold.withValues(alpha: .7)),
        ),
        child: Row(
          children: [
            _TrigramGlyph(bits: trigram.bits),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: HeritageText.sans(
                      size: 10.5,
                      weight: 700,
                      color: HeritageColors.bronze,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    trigram.name,
                    style: HeritageText.serif(
                      size: 15,
                      color: HeritageColors.ink,
                      height: 1.3,
                    ),
                  ),
                  Text(
                    [element, if (strength.isNotEmpty) strength].join(' · '),
                    style: HeritageText.sans(
                      size: 12,
                      weight: 600,
                      color: kdElementColor(element),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Hình 3 hào của một quái (hào dưới cùng ở cuối chuỗi bit nên vẽ ngược lại).
class _TrigramGlyph extends StatelessWidget {
  const _TrigramGlyph({required this.bits});

  final String bits;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = bits.length - 1; i >= 0; i--)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: YaoBar(
              yao: YaoMark(isYang: bits[i] == '1'),
              width: 30,
              height: 4,
            ),
          ),
      ],
    ),
  );
}
