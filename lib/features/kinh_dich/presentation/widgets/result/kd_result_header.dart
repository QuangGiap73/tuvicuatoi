import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/hexagram_glyph.dart';
import '../../../domain/kd_cast.dart';
import '../../../domain/kd_hexagram.dart';

/// Đầu lá quẻ (KD-02): ngày Can Chi, Không Vong, quẻ Bản → quẻ Biến và câu
/// hỏi. Quẻ tĩnh chỉ có một quẻ ở giữa.
class KdResultHeader extends StatelessWidget {
  const KdResultHeader({required this.cast, this.question = '', super.key});

  final KdCast cast;
  final String question;

  @override
  Widget build(BuildContext context) {
    final cal = cast.calendar;
    final day = cal.day?.label ?? '';
    final month = cal.month?.label ?? '';
    final dateLine = [
      if (day.isNotEmpty) 'Ngày $day',
      if (month.isNotEmpty) 'Tháng $month',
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
              if (dateLine.isNotEmpty)
                Text(
                  dateLine,
                  style: HeritageText.sans(
                    size: 12.5,
                    color: HeritageColors.inkLabel,
                  ),
                ),
              if (cal.tuanKhong.isNotEmpty)
                _Pill('Không Vong: ${cal.tuanKhongLabel}'),
            ],
          ),
          const SizedBox(height: 14),
          if (cast.isStatic)
            _Hexagram(
              title: 'QUẺ TĨNH',
              hexagram: cast.ben,
              moving: const [],
              centered: true,
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _Hexagram(
                    title: 'QUẺ BẢN',
                    hexagram: cast.ben,
                    moving: cast.movingLines,
                  ),
                ),
                _Arrow(moving: cast.movingLines),
                Expanded(
                  child: _Hexagram(
                    title: 'QUẺ BIẾN',
                    hexagram: cast.bian,
                    moving: const [],
                  ),
                ),
              ],
            ),
          if (question.isNotEmpty) ...[
            const SizedBox(height: 14),
            _Quote(question),
          ],
        ],
      ),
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

class _Hexagram extends StatelessWidget {
  const _Hexagram({
    required this.title,
    required this.hexagram,
    required this.moving,
    this.centered = false,
  });

  final String title;
  final KdHexagram hexagram;
  final List<int> moving;
  final bool centered;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        title,
        style: HeritageText.sans(
          size: 11.5,
          weight: 700,
          color: HeritageColors.bronze,
          letterSpacing: 1,
        ),
      ),
      const SizedBox(height: 10),
      HexagramGlyph(
        yaos: yaoMarksFromBits(hexagram.bits, moving: moving),
        width: 84,
        yaoHeight: 7,
        gap: 6,
        semanticsLabel: '${hexagram.hanVietName}, quẻ số ${hexagram.id}',
      ),
      const SizedBox(height: 10),
      Text(
        hexagram.hanVietName,
        textAlign: TextAlign.center,
        style: HeritageText.serif(size: 16, color: HeritageColors.ink),
      ),
      Text(
        '#${hexagram.id}',
        style: HeritageText.sans(size: 12, color: HeritageColors.inkMuted),
      ),
    ],
  );
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.moving});

  final List<int> moving;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 44),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          moving.length == 6 ? 'Cả 6 hào' : 'Hào ${moving.join(', ')}',
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 12,
            weight: 700,
            color: HeritageColors.crimson,
          ),
        ),
        const Icon(
          Icons.arrow_right_alt_rounded,
          color: HeritageColors.bronze,
          size: 28,
        ),
        Text(
          'Biến',
          style: HeritageText.sans(size: 12, color: HeritageColors.inkMuted),
        ),
      ],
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
