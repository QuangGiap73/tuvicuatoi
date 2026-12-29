import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/hexagram_glyph.dart';
import '../../../domain/kd_cast.dart';
import '../../../domain/kd_hexagram.dart';

/// Kích thước thiết kế của thẻ chia sẻ (tỉ lệ 9:16). Ảnh xuất ra là kích thước
/// này nhân với `pixelRatio`.
const kKdShareCardSize = Size(360, 640);

/// Thẻ lá quẻ để chia sẻ: nền tối, vàng kim, quẻ Bản → Biến. Câu hỏi chỉ hiện
/// khi người dùng chủ động bật, vì đó có thể là chuyện riêng tư.
class KdShareCard extends StatelessWidget {
  const KdShareCard({required this.cast, this.question = '', super.key});

  final KdCast cast;

  /// Rỗng thì không hiện khối câu hỏi.
  final String question;

  @override
  Widget build(BuildContext context) {
    final cal = cast.calendar;
    final dateLine = [
      if ((cal.day?.label ?? '').isNotEmpty) 'Ngày ${cal.day!.label}',
      if ((cal.month?.label ?? '').isNotEmpty) 'Tháng ${cal.month!.label}',
    ].join(' · ');
    // Material trong suốt để chữ có kiểu mặc định (không gạch chân) dù thẻ
    // được dựng ngoài một trang.
    return Material(
      type: MaterialType.transparency,
      child: SizedBox.fromSize(
        size: kKdShareCardSize,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                HeritageColors.ritualTop,
                HeritageColors.ritualMid,
                HeritageColors.ritualBottom,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(
                  color: HeritageColors.ritualGold.withValues(alpha: .7),
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
                child: Column(
                  children: [
                    Text(
                      'TỬ VI CỦA TÔI',
                      style: HeritageText.sans(
                        size: 12,
                        weight: 700,
                        letterSpacing: 3,
                        color: HeritageColors.ritualGoldSoft,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'LÁ QUẺ KINH DỊCH',
                      style: HeritageText.serif(
                        size: 20,
                        weight: 700,
                        color: HeritageColors.ritualTitle,
                      ),
                    ),
                    if (dateLine.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        dateLine,
                        textAlign: TextAlign.center,
                        style: HeritageText.sans(
                          size: 12,
                          color: HeritageColors.ritualText,
                        ),
                      ),
                    ],
                    // Phần quẻ co lại vừa chỗ còn trống (thẻ có cỡ cố định, chữ ở
                    // máy nào cũng phải nằm gọn trong thẻ).
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _Hexagrams(cast: cast),
                        ),
                      ),
                    ),
                    if (question.isNotEmpty) ...[
                      _Quote(question),
                      const SizedBox(height: 14),
                    ],
                    Text(
                      'Kinh Dịch · Chu Hy bản nghĩa',
                      style: HeritageText.sans(
                        size: 12,
                        color: HeritageColors.ritualText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Hexagrams extends StatelessWidget {
  const _Hexagrams({required this.cast});

  final KdCast cast;

  @override
  Widget build(BuildContext context) {
    if (cast.isStatic) {
      return _One(hexagram: cast.ben, moving: const [], title: 'QUẺ TĨNH');
    }
    final moving = cast.movingLines;
    return Column(
      children: [
        _One(hexagram: cast.ben, moving: moving, title: 'QUẺ BẢN'),
        const SizedBox(height: 14),
        Text(
          moving.length == 6
              ? 'Cả 6 hào động  ↓'
              : 'Hào ${moving.join(', ')} động  ↓',
          style: HeritageText.sans(
            size: 13,
            weight: 700,
            color: HeritageColors.ritualGoldSoft,
          ),
        ),
        const SizedBox(height: 14),
        _One(hexagram: cast.bian, moving: const [], title: 'QUẺ BIẾN'),
      ],
    );
  }
}

class _One extends StatelessWidget {
  const _One({
    required this.hexagram,
    required this.moving,
    required this.title,
  });

  final KdHexagram hexagram;
  final List<int> moving;
  final String title;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        title,
        style: HeritageText.sans(
          size: 11.5,
          weight: 700,
          letterSpacing: 1.5,
          color: HeritageColors.ritualText,
        ),
      ),
      const SizedBox(height: 10),
      HexagramGlyph(
        yaos: yaoMarksFromBits(hexagram.bits, moving: moving),
        width: 104,
        yaoHeight: 8,
        gap: 7,
        color: HeritageColors.ritualGoldSoft,
        movingColor: const Color(0xFFFF8A73),
        isolate: false,
      ),
      const SizedBox(height: 10),
      Text(
        hexagram.hanVietName,
        textAlign: TextAlign.center,
        style: HeritageText.serif(
          size: 20,
          weight: 700,
          color: HeritageColors.ritualTitle,
        ),
      ),
      Text(
        'Quẻ số ${hexagram.id}',
        style: HeritageText.sans(size: 12, color: HeritageColors.ritualText),
      ),
    ],
  );
}

class _Quote extends StatelessWidget {
  const _Quote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: HeritageColors.ritualGold.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: HeritageColors.ritualGold.withValues(alpha: .45),
      ),
    ),
    child: Text(
      '“$text”',
      maxLines: 4,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: HeritageText.serif(
        size: 14,
        color: HeritageColors.ritualTitle,
        height: 1.5,
      ),
    ),
  );
}
