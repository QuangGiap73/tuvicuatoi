import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../assets/heritage_art.dart';
import '../../theme/heritage_tokens.dart';

/// Kiểu khung 9 mảnh của design system v15.
///
/// [slices] là độ rộng viền trong ảnh gốc (pixel), [insets] là độ rộng viền
/// khi hiển thị (dp). Hai giá trị khác nhau và không đối xứng, nên không dùng
/// được `DecorationImage.centerSlice` (nó giả định 4 cạnh bằng nhau và làm
/// méo hoa văn góc).
enum HeritageFrameStyle {
  /// Thẻ lụa ngà viền vàng, kích thước lớn.
  card(
    HeritageArt.cardLight,
    EdgeInsets.fromLTRB(132, 116, 132, 134),
    EdgeInsets.fromLTRB(36, 34, 36, 40),
  ),

  /// Thẻ lụa ngà cho hàng/ô nhỏ.
  cardCompact(
    HeritageArt.cardLight,
    EdgeInsets.fromLTRB(132, 116, 132, 134),
    EdgeInsets.fromLTRB(26, 24, 26, 28),
  ),

  /// Ô nhập liệu và ô con.
  field(
    HeritageArt.subLight,
    EdgeInsets.fromLTRB(54, 44, 54, 44),
    EdgeInsets.fromLTRB(18, 14, 18, 14),
  ),

  /// Thẻ gỗ gụ đỏ sẫm viền vàng (thẻ Hero, thẻ nổi bật trên nền sáng).
  cardDark(HeritageArt.cardDark, EdgeInsets.all(114), EdgeInsets.all(32)),

  /// Thẻ gỗ gụ nhỏ (ô lời khuyên); viền mảnh hơn [cardDark].
  cardDarkCompact(
    HeritageArt.cardDark,
    EdgeInsets.all(114),
    EdgeInsets.all(22),
  ),

  /// Ô gỗ gụ rất nhỏ (ô giờ Hoàng Đạo).
  cardDarkTile(HeritageArt.cardDark, EdgeInsets.all(114), EdgeInsets.all(14)),

  /// Ô đỏ son nhỏ: ngày đang chọn trên thanh ngày.
  tileCrimson(HeritageArt.cardCrimson, EdgeInsets.all(114), EdgeInsets.all(12)),

  /// Ô lụa ngà nhỏ: ngày thường, ô điểm danh chưa tới.
  tile(
    HeritageArt.subLight,
    EdgeInsets.fromLTRB(54, 44, 54, 44),
    EdgeInsets.fromLTRB(11, 10, 11, 10),
  ),

  /// Mảng đỏ son viền vàng của tab đang chọn trên thanh tab đáy.
  plaque(HeritageArt.cardCrimson, EdgeInsets.all(114), EdgeInsets.all(14)),

  /// Ô con thấp hơn (hàng ngày sinh).
  fieldTight(
    HeritageArt.subLight,
    EdgeInsets.fromLTRB(54, 44, 54, 44),
    EdgeInsets.fromLTRB(13, 10, 13, 10),
  );

  const HeritageFrameStyle(this.asset, this.slices, this.insets);

  final String asset;
  final EdgeInsets slices;
  final EdgeInsets insets;
}

/// Thẻ có khung vàng 9 mảnh, nội dung đặt bên trong.
class HeritageFrame extends StatelessWidget {
  const HeritageFrame({
    required this.child,
    this.style = HeritageFrameStyle.card,
    this.padding,
    this.onTap,
    this.shadow = true,
    this.fillWidth = false,
    super.key,
  });

  final Widget child;
  final HeritageFrameStyle style;

  /// Mặc định bằng độ rộng viền hiển thị của [style].
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool shadow;

  /// `true`: thẻ luôn chiếm hết chiều ngang có sẵn thay vì co theo nội dung.
  final bool fillWidth;

  @override
  Widget build(BuildContext context) {
    final padded = Padding(padding: padding ?? style.insets, child: child);
    final content = fillWidth
        ? SizedBox(width: double.infinity, child: padded)
        : padded;
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _NineSlicePainter(
              image: HeritageArt.image(style.asset),
              slices: style.slices,
              insets: style.insets,
              shadow: shadow,
            ),
          ),
        ),
        if (onTap == null)
          content
        else
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(18),
              splashColor: HeritageColors.gold.withValues(alpha: .18),
              highlightColor: HeritageColors.gold.withValues(alpha: .08),
              child: content,
            ),
          ),
      ],
    );
  }
}

class _NineSlicePainter extends CustomPainter {
  _NineSlicePainter({
    required this.image,
    required this.slices,
    required this.insets,
    required this.shadow,
  });

  final ui.Image? image;
  final EdgeInsets slices;
  final EdgeInsets insets;
  final bool shadow;

  static final _brush = Paint()..filterQuality = FilterQuality.medium;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (shadow) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.deflate(3).shift(const Offset(0, 2)),
          const Radius.circular(16),
        ),
        Paint()
          ..color = HeritageColors.cardShadow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
    final image = this.image;
    if (image == null) {
      // Ảnh chưa nạp: vẽ khung phẳng để bố cục không vỡ.
      final shape = RRect.fromRectAndRadius(rect, const Radius.circular(16));
      canvas
        ..drawRRect(shape, Paint()..color = HeritageColors.silkIvory)
        ..drawRRect(
          shape.deflate(.5),
          Paint()
            ..style = PaintingStyle.stroke
            ..color = HeritageColors.gold,
        );
      return;
    }
    // Khung nhỏ hơn tổng viền thì thu viền lại để các góc không chồng nhau.
    final scale = [
      1.0,
      if (insets.horizontal > 0) size.width / insets.horizontal,
      if (insets.vertical > 0) size.height / insets.vertical,
    ].reduce((a, b) => a < b ? a : b);

    final sx = [
      0.0,
      slices.left,
      image.width - slices.right,
      image.width.toDouble(),
    ];
    final sy = [
      0.0,
      slices.top,
      image.height - slices.bottom,
      image.height.toDouble(),
    ];
    final dx = [
      0.0,
      insets.left * scale,
      size.width - insets.right * scale,
      size.width,
    ];
    final dy = [
      0.0,
      insets.top * scale,
      size.height - insets.bottom * scale,
      size.height,
    ];
    for (var x = 0; x < 3; x++) {
      for (var y = 0; y < 3; y++) {
        final target = Rect.fromLTRB(dx[x], dy[y], dx[x + 1], dy[y + 1]);
        if (target.isEmpty) continue;
        canvas.drawImageRect(
          image,
          Rect.fromLTRB(sx[x], sy[y], sx[x + 1], sy[y + 1]),
          target,
          _brush,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_NineSlicePainter old) =>
      old.image != image ||
      old.slices != slices ||
      old.insets != insets ||
      old.shadow != shadow;
}
