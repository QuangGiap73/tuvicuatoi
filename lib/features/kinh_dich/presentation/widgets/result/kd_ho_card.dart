import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/hexagram_glyph.dart';
import '../../../domain/kd_board_views.dart';
import '../../../domain/kd_cast.dart';
import 'kd_ho_sheet.dart';
import 'kd_section_label.dart';

/// Thẻ quẻ Hỗ ở tab "Lời quẻ": hình quẻ, quái từ, lời tổng quan và đường vào
/// bảng Nạp Giáp của quẻ Hỗ (dành cho người muốn xem sâu). Quẻ Hỗ là diễn biến
/// ẩn bên trong sự việc nên đi cùng phần đọc quẻ, không đặt ở bảng Lục Hào.
class KdHoCard extends StatelessWidget {
  const KdHoCard({required this.cast, super.key});

  final KdCast cast;

  @override
  Widget build(BuildContext context) {
    final ho = cast.ho;
    final detail = cast.content.ho;
    final palace = ho.palace;
    final hasBoard = kdHoLines(cast).isNotEmpty;
    final guaci = detail?.guaci ?? '';
    final translation = detail?.guaciTranslation ?? '';
    final overview = detail?.overview ?? '';
    return HeritageFrame(
      fillWidth: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              HexagramGlyph(
                yaos: yaoMarksFromBits(ho.bits),
                width: 54,
                yaoHeight: 5,
                gap: 5,
                semanticsLabel: '${ho.hanVietName}, quẻ số ${ho.id}',
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ho.hanVietName,
                      style: HeritageText.serif(
                        size: 16,
                        color: HeritageColors.ink,
                      ),
                    ),
                    Text(
                      [
                        '#${ho.id}',
                        if (palace != null)
                          'Họ ${palace.name} · ${palace.element}',
                      ].join(' · '),
                      style: HeritageText.sans(
                        size: 11,
                        color: HeritageColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (guaci.isNotEmpty) ...[
            const SizedBox(height: 12),
            const KdSectionLabel('QUÁI TỪ'),
            const SizedBox(height: 4),
            Text(
              guaci,
              style: HeritageText.serif(
                size: 14,
                weight: 500,
                color: HeritageColors.ink,
                height: 1.5,
              ),
            ),
          ],
          if (translation.isNotEmpty) ...[
            const SizedBox(height: 6),
            _Body(translation),
          ],
          if (overview.isNotEmpty) ...[
            const SizedBox(height: 6),
            _Body(overview),
          ],
          if (hasBoard) ...[
            const SizedBox(height: 10),
            _SheetLink(onTap: () => showKdHoSheet(context, cast)),
          ],
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: HeritageText.sans(
      size: 12.5,
      color: HeritageColors.inkLabel,
      height: 1.55,
    ),
  );
}

class _SheetLink extends StatelessWidget {
  const _SheetLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Xem bảng Nạp Giáp của quẻ Hỗ',
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: HeritageColors.gold),
          color: Colors.white.withValues(alpha: .35),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.table_rows_outlined,
              size: 18,
              color: HeritageColors.bronze,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Xem bảng Nạp Giáp của quẻ Hỗ',
                style: HeritageText.sans(
                  size: 12,
                  weight: 600,
                  color: HeritageColors.bronze,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: HeritageColors.bronze,
            ),
          ],
        ),
      ),
    ),
  );
}
