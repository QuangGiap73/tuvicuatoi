import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/hexagram_glyph.dart';
import '../../../domain/kd_journal.dart';
import '../../../domain/kd_reading.dart';
import '../../kd_journal_actions.dart';
import '../../providers/kd_journal_provider.dart';
import '../../providers/kd_opening_provider.dart';

/// Thẻ một lá quẻ đã lưu (KD-05): ngày gieo, huy hiệu "Đã luận giải", hình quẻ,
/// tên Bản → Biến, câu hỏi, cách gieo. Chạm để xem lại, nút thùng rác để xóa.
class KdReadingCard extends ConsumerWidget {
  const KdReadingCard({required this.reading, super.key});

  final KdReadingSummary reading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(kdOpeningProvider.select((id) => id != null));
    final opening = ref.watch(
      kdOpeningProvider.select((id) => id == reading.id),
    );
    final deleting = ref.watch(
      kdJournalProvider.select((s) => s.deletingIds.contains(reading.id)),
    );
    final disabled = busy || deleting;
    final date = kdReadingDateLabel(reading);
    return RepaintBoundary(
      child: Opacity(
        opacity: deleting ? .5 : 1,
        child: Semantics(
          button: true,
          label:
              '${kdReadingTitle(reading)}. ${reading.question}. '
              '${reading.hasInterpretation ? 'Đã luận giải. ' : ''}'
              'Chạm để xem lá quẻ',
          excludeSemantics: true,
          onTap: disabled
              ? null
              : () => KdJournalActions.open(context, ref, reading),
          child: HeritageFrame(
            style: HeritageFrameStyle.cardCompact,
            fillWidth: true,
            padding: const EdgeInsets.fromLTRB(22, 14, 18, 8),
            onTap: disabled
                ? null
                : () => KdJournalActions.open(context, ref, reading),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (date.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 13,
                            color: HeritageColors.bronze,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              date,
                              style: HeritageText.sans(
                                size: 11.5,
                                weight: 500,
                                color: HeritageColors.inkLabel,
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (reading.hasInterpretation) const _Badge('Đã luận giải'),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: HexagramGlyph(
                        yaos: kdReadingYaos(reading),
                        width: 40,
                        yaoHeight: 4.5,
                        gap: 4,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            kdReadingTitle(reading),
                            style: HeritageText.serif(size: 14, height: 1.3),
                          ),
                          if (reading.question.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              reading.question,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: HeritageText.sans(
                                size: 12.5,
                                color: HeritageColors.inkLabel,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        [
                          reading.method.label,
                          if (reading.domainLabel.isNotEmpty)
                            reading.domainLabel,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HeritageText.sans(
                          size: 11,
                          color: HeritageColors.inkMuted,
                        ),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Xóa lá quẻ',
                      excludeSemantics: true,
                      onTap: disabled
                          ? null
                          : () => KdJournalActions.confirmDelete(
                              context,
                              ref,
                              reading,
                            ),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: disabled
                            ? null
                            : () => KdJournalActions.confirmDelete(
                                context,
                                ref,
                                reading,
                              ),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            Icons.delete_outline_rounded,
                            size: 19,
                            color: HeritageColors.bronze,
                          ),
                        ),
                      ),
                    ),
                    if (opening)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: HeritageColors.crimson,
                        ),
                      )
                    else
                      Flexible(
                        flex: 2,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Xem lá quẻ ›',
                            maxLines: 1,
                            style: HeritageText.sans(
                              size: 12,
                              weight: 700,
                              color: HeritageColors.crimson,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFBF0), Color(0xFFF3E2BA)],
      ),
      border: Border.all(color: const Color(0xB3C9A35B)),
    ),
    child: Text(
      text,
      style: HeritageText.sans(
        size: 10.5,
        weight: 700,
        color: HeritageColors.crimson,
      ),
    ),
  );
}
