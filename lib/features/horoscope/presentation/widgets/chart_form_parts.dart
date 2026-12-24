import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';

/// Nhãn viết hoa phía trên mỗi ô của form lập lá số.
class ChartFieldLabel extends StatelessWidget {
  const ChartFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: HeritageText.sans(
        size: 11,
        weight: 700,
        color: HeritageColors.inkLabel,
        letterSpacing: .4,
      ),
    ),
  );
}

/// Ô hai dòng (giá trị + chú thích) của form: ngày sinh, giờ sinh, năm xem.
///
/// Giá trị luôn một dòng (co chữ khi dài) và chú thích có số dòng cố định nên
/// ô không giãn cao khi người dùng chọn giá trị.
class ChartFieldTile extends StatelessWidget {
  const ChartFieldTile({
    required this.title,
    required this.subtitle,
    this.isPlaceholder = false,
    this.subtitleLines = 1,
    this.trailing,
    this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final bool isPlaceholder;
  final int subtitleLines;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final subtitleStyle = HeritageText.sans(
      size: 10.5,
      color: HeritageColors.inkMuted,
      height: 1.3,
    );
    return HeritageFrame(
      style: HeritageFrameStyle.fieldTight,
      shadow: false,
      fillWidth: true,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(20, 13, 10, 13),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    maxLines: 1,
                    style: HeritageText.sans(
                      size: 14,
                      weight: 700,
                      color: isPlaceholder
                          ? HeritageColors.inkMuted.withValues(alpha: .7)
                          : HeritageColors.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                SizedBox(
                  height: subtitleStyle.fontSize! * 1.3 * subtitleLines,
                  child: Text(
                    subtitle,
                    maxLines: subtitleLines,
                    overflow: TextOverflow.ellipsis,
                    style: subtitleStyle,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// Nhãn nhỏ trong khung vàng góc vát, đuôi là mũi tên đặc ("12 Chi ▾").
class ChartPillTag extends StatelessWidget {
  const ChartPillTag(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.tile,
    shadow: false,
    padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          style: HeritageText.sans(
            size: 12,
            weight: 800,
            color: HeritageColors.crimson,
          ),
        ),
        const SizedBox(width: 6),
        const CustomPaint(
          size: Size(9, 6),
          painter: _GlyphPainter(_Glyph.triangleDown),
        ),
      ],
    ),
  );
}

/// Ô vuông vát góc chứa dấu ‹ hoặc ›.
class ChartChevronTile extends StatelessWidget {
  const ChartChevronTile({
    required this.forward,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
    super.key,
  });

  final bool forward;
  final String tooltip;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: enabled,
    label: tooltip,
    excludeSemantics: true,
    child: Opacity(
      opacity: enabled ? 1 : .4,
      child: SizedBox(
        width: 40,
        height: 40,
        child: HeritageFrame(
          style: HeritageFrameStyle.tile,
          shadow: false,
          onTap: enabled ? onTap : null,
          child: Center(
            child: CustomPaint(
              size: const Size(8, 13),
              painter: _GlyphPainter(
                forward ? _Glyph.chevronRight : _Glyph.chevronLeft,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

enum _Glyph { triangleDown, chevronLeft, chevronRight }

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph);

  final _Glyph glyph;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = HeritageColors.crimson
      ..isAntiAlias = true;
    final w = size.width, h = size.height;
    switch (glyph) {
      case _Glyph.triangleDown:
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..lineTo(w, 0)
            ..lineTo(w / 2, h)
            ..close(),
          paint,
        );
      case _Glyph.chevronLeft || _Glyph.chevronRight:
        final left = glyph == _Glyph.chevronLeft;
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        final tip = left ? 1.3 : w - 1.3;
        final base = left ? w - 1.3 : 1.3;
        canvas.drawPath(
          Path()
            ..moveTo(base, 1.3)
            ..lineTo(tip, h / 2)
            ..lineTo(base, h - 1.3),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) => old.glyph != glyph;
}
