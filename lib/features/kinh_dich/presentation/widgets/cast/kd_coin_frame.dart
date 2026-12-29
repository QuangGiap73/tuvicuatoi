import 'package:flutter/material.dart';

const _edgeDark = Color(0xFF5C3B0C);

/// Lỗ vuông giữa đồng, **thủng thật** (nhìn xuyên ra nền). Số đo theo bán kính.
RRect kdCoinHole(Offset c, double r) => RRect.fromRectAndRadius(
  Rect.fromCenter(center: c, width: r * .48, height: r * .48),
  Radius.circular(r * .02),
);

RRect _frameOf(Offset c, double r) => RRect.fromRectAndRadius(
  Rect.fromCenter(center: c, width: r * .64, height: r * .64),
  Radius.circular(r * .05),
);

/// Khung vuông nổi quanh lỗ, ánh sáng từ trên-trái: mặt khung sáng ở trên-trái
/// và tối dần xuống dưới-phải, viền ngoài đậm bao quanh, thành trong lỗ tối ở
/// trên-trái (khuất sáng) và sáng ở dưới-phải, lòng lỗ có bóng nhẹ ở hai mép
/// trên và trái.
void paintKdCoinFrame(
  Canvas canvas,
  Offset c,
  double r, {
  required bool isBack,
}) {
  final frame = _frameOf(c, r);
  final hole = kdCoinHole(c, r);
  final holePath = Path()..addRRect(hole);
  Path ring(RRect shape) =>
      Path.combine(PathOperation.difference, Path()..addRRect(shape), holePath);
  Shader diagonal(List<Color> colors) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: colors,
  ).createShader(frame.outerRect);

  canvas
    ..drawPath(
      ring(frame.shift(Offset(r * .012, r * .02))),
      Paint()
        ..color = const Color(0x4D000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .02),
    )
    ..drawPath(
      ring(frame),
      Paint()
        ..shader = diagonal(
          isBack
              ? const [Color(0xFFF0D283), Color(0xFFD4A94E), Color(0xFFA4721B)]
              : const [Color(0xFFE3C070), Color(0xFFB98B33), Color(0xFF7E5818)],
        ),
    )
    ..drawRRect(
      frame,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .024
        ..shader = diagonal(const [Color(0xFF7A5A22), _edgeDark]),
    );

  // Thành trong lỗ: vẽ ngoài mép lỗ để không che phần thủng.
  final edge = r * .022;
  final inner = hole.outerRect.inflate(edge / 2);
  Paint pen(Color color) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = edge
    ..color = color;
  canvas
    ..drawPath(
      Path()
        ..moveTo(inner.left, inner.bottom)
        ..lineTo(inner.left, inner.top)
        ..lineTo(inner.right, inner.top),
      pen(const Color(0xD97D6A45)),
    )
    ..drawPath(
      Path()
        ..moveTo(inner.right, inner.top)
        ..lineTo(inner.right, inner.bottom)
        ..lineTo(inner.left, inner.bottom),
      pen(const Color(0xE6E8D3A0)),
    );

  // Bóng nhẹ trong lòng lỗ ở mép trên và mép trái.
  final h = hole.outerRect;
  final w = r * .07;
  Paint fade(Rect area, Alignment from, Alignment to) => Paint()
    ..shader = LinearGradient(
      begin: from,
      end: to,
      colors: const [Color(0x40281804), Color(0x00281804)],
    ).createShader(area);
  final top = Rect.fromLTWH(h.left, h.top, h.width, w);
  final left = Rect.fromLTWH(h.left, h.top, w, h.height);
  canvas
    ..drawRect(top, fade(top, Alignment.topCenter, Alignment.bottomCenter))
    ..drawRect(left, fade(left, Alignment.centerLeft, Alignment.centerRight));
}
