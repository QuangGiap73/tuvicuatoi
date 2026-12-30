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
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
        // Quẻ chủ là quẻ chính của lá quẻ nên nền ấm và viền đỏ son rõ hơn.
        decoration: BoxDecoration(
          color: accent
              ? HeritageColors.crimson.withValues(alpha: .1)
              : Colors.white.withValues(alpha: .4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: accent
                ? HeritageColors.crimson.withValues(alpha: .65)
                : HeritageColors.gold.withValues(alpha: .65),
            width: accent ? 1.4 : 1,
          ),
        ),
        child: compact ? _row(home) : _column(home),
      ),
    );
  }

  /// Hào động có dấu ○ / × nằm ngoài thân hình (mọi hào dài bằng nhau); đẩy hình
  /// sang phải nửa chỗ dấu để thân hình quẻ nằm giữa thẻ.
  Widget get _glyph => Padding(
    padding: EdgeInsets.only(left: moving.isEmpty ? 0 : 5 * 2.2),
    child: HexagramGlyph(
      yaos: yaoMarksFromBits(hexagram.bits, moving: moving),
      width: 54,
      yaoHeight: 5,
      gap: 5,
      alignMarks: true,
    ),
  );

  TextStyle get _labelStyle => HeritageText.sans(
    size: 10.5,
    weight: 700,
    color: HeritageColors.bronze,
    letterSpacing: .6,
  );

  TextStyle get _homeStyle =>
      HeritageText.sans(size: 10.5, color: HeritageColors.inkLabel);

  /// Hai quái một dòng, tên quẻ một dòng ("Thủy Hỏa" / "Ký Tế"). Thẻ hẹp thì
  /// thu chữ lại cho vừa chứ không bẻ thêm dòng. [pad]: tên một dòng thêm dòng
  /// trống để ba thẻ có hình quẻ cùng độ cao.
  Widget _name(TextAlign align, {required bool pad}) {
    final parts = hexagram.nameLines;
    final text = pad && parts.length == 1
        ? '${parts.first}\n'
        : parts.join('\n');
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: align == TextAlign.center
          ? Alignment.center
          : Alignment.centerLeft,
      child: Text(
        text,
        textAlign: align,
        style: HeritageText.serif(
          size: 14,
          color: HeritageColors.crimson,
          height: 1.25,
        ),
      ),
    );
  }

  /// "Họ Khảm · Thủy" luôn một dòng: hẹp quá thì thu chữ lại một chút.
  Widget _homeLine(String home, TextAlign align) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: align == TextAlign.center
        ? Alignment.center
        : Alignment.centerLeft,
    child: Text(home, maxLines: 1, style: _homeStyle),
  );

  Widget _column(String home) => Column(
    children: [
      Text(
        '$label #${hexagram.id}',
        textAlign: TextAlign.center,
        style: _labelStyle,
      ),
      const SizedBox(height: 4),
      _name(TextAlign.center, pad: true),
      Expanded(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: _glyph,
          ),
        ),
      ),
      if (home.isNotEmpty) _homeLine(home, TextAlign.center),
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
            _name(TextAlign.start, pad: false),
            if (home.isNotEmpty) _homeLine(home, TextAlign.start),
          ],
        ),
      ),
    ],
  );
}
