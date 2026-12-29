import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/hexagram_glyph.dart';
import '../../../domain/kd_hexagram.dart';

/// Thẻ một quẻ ở đầu lá quẻ: "CHỦ #37", tên quẻ, hình quẻ (hào động có ○ / ×)
/// và "Họ Tốn · Mộc" sát đáy thẻ. Ba thẻ đặt cạnh nhau cao bằng nhau nên dòng
/// "Họ" luôn thẳng hàng dù tên quẻ dài ngắn khác nhau.
class KdHeaderHexagram extends StatelessWidget {
  const KdHeaderHexagram({
    required this.label,
    required this.hexagram,
    this.moving = const [],
    this.accent = false,
    this.compact = false,
    super.key,
  });

  /// "CHỦ", "HỖ", "BIẾN" hoặc "TĨNH".
  final String label;
  final KdHexagram hexagram;
  final List<int> moving;

  /// Tô nhẹ sắc đỏ cho quẻ chủ, quẻ chính của lá quẻ.
  final bool accent;

  /// Màn hẹp / chữ lớn: thẻ nằm ngang (hình quẻ bên trái, chữ bên phải) để chữ
  /// không bị bẻ từng chữ cái.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palace = hexagram.palace;
    final home = palace == null
        ? ''
        : 'Họ ${palace.name}'
              '${palace.element.isEmpty ? '' : ' · ${palace.element}'}';
    return Semantics(
      container: true,
      label:
          'Quẻ ${label.toLowerCase()}: ${hexagram.hanVietName}, '
          'quẻ số ${hexagram.id}${home.isEmpty ? '' : ', $home'}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
        decoration: BoxDecoration(
          color: accent
              ? HeritageColors.crimson.withValues(alpha: .06)
              : Colors.white.withValues(alpha: .4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: accent
                ? HeritageColors.crimson.withValues(alpha: .3)
                : HeritageColors.gold.withValues(alpha: .65),
          ),
        ),
        child: compact ? _row(home) : _column(home),
      ),
    );
  }

  HexagramGlyph get _glyph => HexagramGlyph(
    yaos: yaoMarksFromBits(hexagram.bits, moving: moving),
    width: 54,
    yaoHeight: 5,
    gap: 5,
  );

  TextStyle get _labelStyle => HeritageText.sans(
    size: 10.5,
    weight: 700,
    color: HeritageColors.bronze,
    letterSpacing: .6,
  );

  TextStyle get _homeStyle =>
      HeritageText.sans(size: 10.5, color: HeritageColors.inkLabel);

  Widget _name(TextAlign align) => Text(
    hexagram.hanVietName,
    textAlign: align,
    style: HeritageText.serif(size: 13, color: HeritageColors.crimson),
  );

  Widget _column(String home) => Column(
    children: [
      Text(
        '$label #${hexagram.id}',
        textAlign: TextAlign.center,
        style: _labelStyle,
      ),
      const SizedBox(height: 4),
      _name(TextAlign.center),
      Expanded(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: _glyph,
          ),
        ),
      ),
      if (home.isNotEmpty)
        Text(home, textAlign: TextAlign.center, style: _homeStyle),
    ],
  );

  Widget _row(String home) => Row(
    children: [
      _glyph,
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$label #${hexagram.id}', style: _labelStyle),
            const SizedBox(height: 2),
            _name(TextAlign.start),
            if (home.isNotEmpty) Text(home, style: _homeStyle),
          ],
        ),
      ),
    ],
  );
}
