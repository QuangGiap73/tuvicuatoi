import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/palm_mole.dart';
import '../result/palm_section_card.dart';
import 'palm_mole_dot.dart';

/// Luận giải một nốt ruồi: tên vùng, nhãn tốt/xấu, tóm tắt và các mục chi tiết
/// (mục nào máy chủ không trả thì bỏ qua). Nốt còn khóa chỉ có phần tóm tắt.
class PalmMoleItemCard extends StatelessWidget {
  const PalmMoleItemCard({required this.number, required this.item, super.key});

  final int number;
  final PalmMoleItem item;

  @override
  Widget build(BuildContext context) {
    final sections = <(String, String)>[
      ('Ý nghĩa', item.explanation),
      ('Tính cách', item.characterInsight),
      ('Sự nghiệp & tài lộc', item.careerInsight),
      ('Tình duyên & gia đình', item.loveInsight),
      if (item.lineNote.isNotEmpty)
        (
          item.onLineLabel.isEmpty
              ? 'Gặp đường chỉ tay'
              : 'Gặp ${item.onLineLabel}',
          item.lineNote,
        ),
      ('Lời khuyên', item.practicalTip),
      ('Tu dưỡng', item.cultivation),
      ('Nhắc nhẹ', item.gentleReminder),
    ].where((s) => s.$2.isNotEmpty).toList();
    return RepaintBoundary(
      child: PalmItemCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PalmMoleDot(number: number, tone: item.tone, diameter: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.zoneTitle.isEmpty
                            ? 'Nốt số $number'
                            : item.zoneTitle,
                        style: HeritageText.serif(
                          size: 15,
                          color: HeritageColors.crimson,
                        ),
                      ),
                      if (item.zoneDetail.isNotEmpty)
                        Text(
                          item.zoneDetail,
                          style: HeritageText.sans(
                            size: 11,
                            height: 1.4,
                            color: HeritageColors.inkMuted,
                          ),
                        ),
                      if (item.classicTitle.isNotEmpty)
                        Text(
                          item.classicTitle,
                          style: HeritageText.sans(
                            size: 11,
                            height: 1.4,
                            color: HeritageColors.inkMuted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Nhãn máy chủ có thể dài ("Nâu đậm · Tích lũy chắc chắn & bền
            // bỉ"): để Wrap tự xuống dòng thay vì ép chung hàng với tiêu đề.
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (item.badge.isNotEmpty) _Badge(item.badge, item.tier),
                Text(
                  '${item.tone.label} · ${item.elevation.label} · ${item.size.label}',
                  style: palmLabelStyle(),
                ),
              ],
            ),
            if (item.summary.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                item.summary,
                style: HeritageText.sans(
                  size: 12.5,
                  weight: 600,
                  color: HeritageColors.ink,
                  height: 1.5,
                ),
              ),
            ],
            if (item.strengths.isNotEmpty) ...[
              const SizedBox(height: 8),
              for (final s in item.strengths)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text('• $s', style: palmBodyStyle()),
                ),
            ],
            for (final (title, body) in sections) ...[
              const SizedBox(height: 10),
              Text(title.toUpperCase(), style: palmLabelStyle()),
              const SizedBox(height: 3),
              Text(
                body,
                style: HeritageText.reading(
                  size: 14.5,
                  color: HeritageColors.ink,
                ),
              ),
            ],
            if (item.isLocked) const _LockedNote(),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.label, this.tier);

  final String label;
  final String tier;

  @override
  Widget build(BuildContext context) {
    final color = switch (palmMoleTierOf(tier)) {
      PalmMoleTier.good => const Color(0xFF2E7D4F),
      PalmMoleTier.caution => const Color(0xFFB7791F),
      PalmMoleTier.neutral => HeritageColors.bronze,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color.withValues(alpha: .14),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: HeritageText.sans(size: 10.5, weight: 700, color: color),
      ),
    );
  }
}

class _LockedNote extends StatelessWidget {
  const _LockedNote();

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      color: const Color(0x14000000),
    ),
    child: Row(
      children: [
        const Icon(Icons.lock_outline_rounded, color: HeritageColors.bronze),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Luận giải chi tiết (tính cách, sự nghiệp, tình duyên, lời '
            'khuyên) được mở khi mở khóa trọn bộ.',
            style: HeritageText.sans(
              size: 11.5,
              height: 1.45,
              color: HeritageColors.inkMuted,
            ),
          ),
        ),
      ],
    ),
  );
}
