import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/kd_ti_yong.dart';
import 'kd_element_color.dart';

Color _toneColor(KdFortuneTone tone) => switch (tone) {
  KdFortuneTone.good => const Color(0xFF2F6B4F),
  KdFortuneTone.bad => const Color(0xFFB23A1E),
  KdFortuneTone.neutral => HeritageColors.bronze,
};

/// Một giai đoạn trong thẻ Thể – Dụng: tên, Dụng lúc đó, quan hệ và kết luận.
class KdTiYongStageTile extends StatelessWidget {
  const KdTiYongStageTile({required this.stage, super.key});

  final KdTiYongStage stage;

  @override
  Widget build(BuildContext context) {
    final relation = stage.relationInfo;
    final target = stage.targetTrigram;
    final color = _toneColor(stage.tone);
    final targetText = target == null
        ? ''
        : [
            'Dụng lúc này: ${target.name}',
            if (stage.targetElement.isNotEmpty) stage.targetElement,
            if (stage.targetStrength.isNotEmpty) stage.targetStrength,
          ].join(' · ');
    return MergeSemantics(
      child: Semantics(
        label:
            '${stage.title}. $targetText. '
            '${relation?.label ?? stage.relation}. ${stage.fortune}',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .3),
            borderRadius: BorderRadius.circular(10),
            border: Border(left: BorderSide(color: color, width: 3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Wrap: máy hẹp / chữ lớn thì nhãn kết luận rớt xuống dòng dưới.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(
                    stage.title,
                    style: HeritageText.sans(
                      size: 12.5,
                      weight: 700,
                      color: HeritageColors.ink,
                      height: 1.35,
                    ),
                  ),
                  _FortuneChip(text: stage.fortune, color: color),
                ],
              ),
              if (targetText.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  targetText,
                  style: HeritageText.sans(
                    size: 11.5,
                    color: kdElementColor(stage.targetElement),
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Text(
                relation?.label ?? stage.relation,
                style: HeritageText.sans(
                  size: 13,
                  weight: 700,
                  color: color,
                  height: 1.4,
                ),
              ),
              if (relation != null)
                Text(
                  relation.meaning,
                  style: HeritageText.sans(
                    size: 12,
                    color: HeritageColors.inkLabel,
                    height: 1.5,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FortuneChip extends StatelessWidget {
  const _FortuneChip({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: color.withValues(alpha: .7)),
    ),
    child: Text(
      text,
      style: HeritageText.sans(size: 11.5, weight: 700, color: color),
    ),
  );
}
