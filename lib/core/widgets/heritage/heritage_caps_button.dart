import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../assets/heritage_art.dart';
import '../../theme/heritage_tokens.dart';

enum HeritageTone {
  crimson(HeritageColors.onCrimson),
  gold(HeritageColors.onGold),
  obsidian(HeritageColors.onDarkGold);

  const HeritageTone(this.foreground);
  final Color foreground;
}

/// Hai cấp nút của v15: CTA chính 42dp và pill/chip 30dp.
enum HeritageCapsSize {
  button(height: 42, horizontalPadding: 24, fontSize: 12),
  pill(height: 30, horizontalPadding: 19, fontSize: 11);

  const HeritageCapsSize({
    required this.height,
    required this.horizontalPadding,
    required this.fontSize,
  });

  final double height;
  final double horizontalPadding;
  final double fontSize;

  CapsArt art(HeritageTone tone) => switch ((this, tone)) {
    (button, HeritageTone.crimson) => HeritageArt.buttonCrimson,
    (button, HeritageTone.gold) => HeritageArt.buttonGold,
    (button, HeritageTone.obsidian) => HeritageArt.buttonObsidian,
    (pill, HeritageTone.crimson) => HeritageArt.pillCrimson,
    (pill, HeritageTone.gold) => HeritageArt.pillGold,
    (pill, HeritageTone.obsidian) => HeritageArt.pillObsidian,
  };
}

/// Nút hoa sen ghép 3 phần: hai đầu giữ nguyên tỉ lệ, thân kéo giãn, nên
/// hoa văn không bị méo dù nhãn dài hay ngắn.
class HeritageCapsButton extends StatelessWidget {
  /// Tỉ lệ bề ngang đầu nút (hoa văn) mà nhãn phải chừa ra.
  static const _ornamentClearance = .9;

  const HeritageCapsButton({
    required this.label,
    required this.onPressed,
    this.tone = HeritageTone.crimson,
    this.size = HeritageCapsSize.button,
    this.leading,
    this.trailing,
    this.leadingWidget,
    this.fontSize,
    this.letterSpacing,
    this.horizontalPadding,
    this.decorative = false,
    this.expand = false,
    this.shrinkLabel = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final HeritageTone tone;
  final HeritageCapsSize size;
  final IconData? leading;
  final IconData? trailing;

  /// Biểu tượng tuỳ biến (SVG logo hãng...) thay cho [leading].
  final Widget? leadingWidget;

  /// Ghi đè cỡ chữ mặc định của [size] (vd. nhãn dài).
  final double? fontSize;
  final double? letterSpacing;

  /// Ghi đè lề ngang của [size] (nút trong ô hẹp).
  final double? horizontalPadding;

  /// Nhãn trang trí (không bấm được, không mờ đi như nút bị vô hiệu).
  final bool decorative;

  /// `true`: chiếm hết chiều ngang có sẵn. `false`: vừa nhãn.
  final bool expand;

  /// `true`: nhãn thu nhỏ cho vừa nút thay vì bị cắt bằng "…" (nút chia đều
  /// bề ngang, nhãn ngắn).
  final bool shrinkLabel;

  @override
  Widget build(BuildContext context) {
    final art = size.art(tone);
    final left = HeritageArt.image(art.left);
    final right = HeritageArt.image(art.right);
    final capsWidth = left == null || right == null
        ? 0.0
        : size.height * (left.width / left.height) +
              size.height * (right.width / right.height);
    final foreground = tone.foreground;
    final style = HeritageText.sans(
      size: fontSize ?? size.fontSize,
      weight: 700,
      color: foreground,
      letterSpacing: letterSpacing ?? 0,
    );
    final iconSize = (fontSize ?? size.fontSize) + 2;
    // Với pill/chip, lề ngang ghi đè không được nhỏ hơn vùng hoa văn của đầu
    // nút, nếu không nhãn đè lên hoa văn và lệch về một phía (đầu đỏ son rộng
    // hơn đầu vàng). Nút lớn giữ nguyên lề của thiết kế (nhãn dài trong ô hẹp).
    final padding = horizontalPadding == null
        ? size.horizontalPadding
        : size != HeritageCapsSize.pill
        ? horizontalPadding!
        : math.max(
            horizontalPadding!,
            left == null
                ? 0.0
                : size.height * (left.width / left.height) * _ornamentClearance,
          );

    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leadingWidget != null) ...[
          leadingWidget!,
          const SizedBox(width: 6),
        ] else if (leading != null) ...[
          Icon(leading, size: iconSize, color: foreground),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: shrinkLabel
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, maxLines: 1, style: style),
                )
              : Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 6),
          Icon(trailing, size: iconSize, color: foreground),
        ],
      ],
    );

    final surface = Stack(
      // Chế độ giãn: Material nhận đúng chiều ngang cha cấp, không co theo nhãn.
      fit: expand ? StackFit.passthrough : StackFit.loose,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _CapsPainter(
              left: left,
              middle: HeritageArt.image(art.middle),
              right: right,
            ),
          ),
        ),
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            customBorder: const StadiumBorder(),
            splashColor: Colors.white.withValues(alpha: .2),
            child: SizedBox(
              height: size.height,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: padding),
                child: Center(widthFactor: expand ? null : 1, child: row),
              ),
            ),
          ),
        ),
      ],
    );

    final enabled = onPressed != null;
    if (decorative) {
      return Semantics(
        label: label,
        excludeSemantics: true,
        child: expand
            ? SizedBox(width: double.infinity, child: surface)
            : ConstrainedBox(
                constraints: BoxConstraints(minWidth: capsWidth),
                child: surface,
              ),
      );
    }
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : .55,
        child: expand
            ? SizedBox(width: double.infinity, child: surface)
            : ConstrainedBox(
                constraints: BoxConstraints(minWidth: capsWidth),
                child: surface,
              ),
      ),
    );
  }
}

class _CapsPainter extends CustomPainter {
  _CapsPainter({required this.left, required this.middle, required this.right});

  final ui.Image? left;
  final ui.Image? middle;
  final ui.Image? right;

  static final _brush = Paint()..filterQuality = FilterQuality.medium;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final w = size.width;
    // Bóng mềm dưới nút.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(h * .16).shift(const Offset(0, 2)),
        Radius.circular(h / 2),
      ),
      Paint()
        ..color = HeritageColors.controlShadow
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    final l = left, m = middle, r = right;
    if (l == null || m == null || r == null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(h / 2)),
        Paint()..color = HeritageColors.crimson,
      );
      return;
    }
    final leftWidth = math.min(w / 2, h * l.width / l.height);
    final rightWidth = math.min(w / 2, h * r.width / r.height);
    void blit(ui.Image image, Rect target) => canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      target,
      _brush,
    );

    // Thân chồng 1px vào hai đầu để không hở đường kẻ ở DPI lẻ.
    blit(m, Rect.fromLTRB(leftWidth - 1, 0, w - rightWidth + 1, h));
    blit(l, Rect.fromLTWH(0, 0, leftWidth, h));
    blit(r, Rect.fromLTWH(w - rightWidth, 0, rightWidth, h));
  }

  @override
  bool shouldRepaint(_CapsPainter old) =>
      old.left != left || old.middle != middle || old.right != right;
}
