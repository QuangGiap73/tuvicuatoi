import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/kd_cast.dart';
import '../../../domain/kd_cast_facts.dart';
import 'kd_cast_details.dart';
import 'kd_header_hexagram.dart';

/// Đầu lá quẻ (KD-02): phương pháp và giờ gieo, Không Vong, câu hỏi, ba quẻ
/// Bản · Hỗ · Biến cạnh nhau và khối gập "Chi tiết lập quẻ". Quẻ tĩnh chỉ có
/// Bản và Hỗ.
class KdResultHeader extends StatelessWidget {
  const KdResultHeader({required this.cast, this.question = '', super.key});

  final KdCast cast;
  final String question;

  @override
  Widget build(BuildContext context) {
    final cal = cast.calendar;
    final facts = KdCastFacts.of(cast);
    final lead = [
      facts.method,
      if (facts.shortTime.isNotEmpty) facts.shortTime,
    ].join(' · ');
    return HeritageFrame(
      fillWidth: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                lead,
                style: HeritageText.sans(
                  size: 12.5,
                  color: HeritageColors.inkLabel,
                ),
              ),
              if (cal.tuanKhong.isNotEmpty)
                _Pill('Không Vong: ${cal.tuanKhongLabel}'),
            ],
          ),
          if (question.isNotEmpty) ...[
            const SizedBox(height: 12),
            _Quote(question),
          ],
          const SizedBox(height: 14),
          _Hexagrams(cast: cast),
          const SizedBox(height: 10),
          Text(
            cast.isStatic
                ? 'Quẻ tĩnh, không hào nào động. Quẻ hỗ là diễn biến ẩn bên '
                      'trong.'
                : 'Hào ${cast.movingLines.join(', ')} động: quẻ chủ biến '
                      'thành quẻ biến. Quẻ hỗ là diễn biến ẩn bên trong.',
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 10.5,
              color: HeritageColors.inkMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          KdCastDetails(cast: cast),
        ],
      ),
    );
  }
}

class _Hexagrams extends StatelessWidget {
  const _Hexagrams({required this.cast});

  final KdCast cast;

  @override
  Widget build(BuildContext context) {
    final bigText = MediaQuery.textScalerOf(context).scale(12) / 12 > 1.15;
    return LayoutBuilder(
      builder: (context, box) {
        final count = cast.isStatic ? 2 : 3;
        final cardWidth = (box.maxWidth - 6 * (count - 1)) / count;
        // Thẻ quá hẹp (màn nhỏ, chữ lớn): xếp dọc, mỗi quẻ một hàng.
        final compact = bigText || cardWidth < 78;
        final cards = <Widget>[
          KdHeaderHexagram(
            label: cast.isStatic ? 'TĨNH' : 'CHỦ',
            hexagram: cast.ben,
            moving: cast.movingLines,
            accent: true,
            compact: compact,
          ),
          KdHeaderHexagram(label: 'HỖ', hexagram: cast.ho, compact: compact),
          if (!cast.isStatic)
            KdHeaderHexagram(
              label: 'BIẾN',
              hexagram: cast.bian,
              compact: compact,
            ),
        ];
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                cards[i],
              ],
            ],
          );
        }
        // Ba thẻ cao bằng nhau (IntrinsicHeight) để dòng "Họ" sát đáy thẳng hàng.
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(child: cards[i]),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: HeritageColors.gold.withValues(alpha: .18),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: HeritageColors.gold.withValues(alpha: .7)),
    ),
    child: Text(
      text,
      style: HeritageText.sans(
        size: 12,
        weight: 600,
        color: HeritageColors.onGold,
      ),
    ),
  );
}

class _Quote extends StatelessWidget {
  const _Quote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: HeritageColors.gold.withValues(alpha: .16),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: HeritageColors.gold.withValues(alpha: .55)),
    ),
    child: Text(
      '“$text”',
      style: HeritageText.serif(
        size: 14,
        weight: 500,
        color: HeritageColors.inkLabel,
        height: 1.5,
      ),
    ),
  );
}
