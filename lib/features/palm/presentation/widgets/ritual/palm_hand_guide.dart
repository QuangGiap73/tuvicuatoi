import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';

/// Khung căn bàn tay: viền bàn tay nét đứt vàng + 4 đường Tam Tài mẫu + 4 góc
/// ngắm. Chỉ để người dùng căn vị trí (không phải kết quả nhận diện). Vẽ một
/// lần rồi giữ nguyên: không vẽ lại khi xem trước camera chạy.
class PalmHandGuide extends StatelessWidget {
  const PalmHandGuide({this.flipped = false, super.key});

  /// Lật ngang khung bàn tay (tay trái ↔ tay phải).
  final bool flipped;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: _CornersPainter()),
          Padding(
            padding: const EdgeInsets.all(26),
            child: Transform.flip(
              flipX: flipped,
              child: const CustomPaint(painter: _HandPainter()),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Bốn đường Tam Tài, thứ tự và màu theo chú thích của thiết kế.
const palmGuideLegend = [
  ('Sinh', Color(0xFFF87171)),
  ('Trí', Color(0xFFF0D388)),
  ('Tâm', Color(0xFF6EE7B7)),
  ('Định Mệnh', Color(0xFF7DD3FC)),
];

class _HandPainter extends CustomPainter {
  const _HandPainter();

  // Toạ độ vẽ trong ô 192×240.
  static const _w = 192.0;
  static const _h = 240.0;

  static Path _outline() => Path()
    ..moveTo(52, 234)
    ..lineTo(38, 152)
    ..cubicTo(33, 128, 27, 112, 27, 94)
    ..lineTo(27, 66)
    ..quadraticBezierTo(27, 53, 38, 53)
    ..quadraticBezierTo(49, 53, 49, 66)
    ..lineTo(51, 98)
    ..lineTo(55, 42)
    ..quadraticBezierTo(55, 28, 66, 28)
    ..quadraticBezierTo(77, 28, 77, 42)
    ..lineTo(79, 96)
    ..lineTo(84, 26)
    ..quadraticBezierTo(84, 12, 96, 12)
    ..quadraticBezierTo(108, 12, 108, 26)
    ..lineTo(110, 96)
    ..lineTo(115, 40)
    ..quadraticBezierTo(115, 26, 126, 26)
    ..quadraticBezierTo(137, 26, 137, 40)
    ..lineTo(138, 112)
    ..lineTo(141, 150)
    ..cubicTo(150, 140, 164, 116, 172, 104)
    ..quadraticBezierTo(184, 98, 183, 112)
    ..cubicTo(180, 140, 168, 172, 158, 192)
    ..lineTo(142, 234)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = (size.width / _w).clamp(0, size.height / _h).toDouble();
    canvas
      ..translate((size.width - _w * scale) / 2, (size.height - _h * scale) / 2)
      ..scale(scale);

    final dash = Paint()
      ..color = HeritageColors.ritualGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (final PathMetric metric in _outline().computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 11) {
        canvas.drawPath(metric.extractPath(at, at + 6), dash);
      }
    }

    void line(Path path, Color color, Offset from, Offset to) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, paint);
      final dot = Paint()..color = color;
      canvas
        ..drawCircle(from, 3.4, dot)
        ..drawCircle(to, 3.4, dot);
    }

    line(
      Path()
        ..moveTo(122, 124)
        ..quadraticBezierTo(132, 172, 98, 216),
      palmGuideLegend[0].$2,
      const Offset(122, 124),
      const Offset(98, 216),
    );
    line(
      Path()
        ..moveTo(46, 142)
        ..quadraticBezierTo(88, 132, 122, 124),
      palmGuideLegend[1].$2,
      const Offset(46, 142),
      const Offset(122, 124),
    );
    line(
      Path()
        ..moveTo(42, 118)
        ..quadraticBezierTo(80, 108, 126, 100),
      palmGuideLegend[2].$2,
      const Offset(42, 118),
      const Offset(126, 100),
    );
    line(
      Path()
        ..moveTo(86, 104)
        ..lineTo(84, 214),
      palmGuideLegend[3].$2,
      const Offset(86, 104),
      const Offset(84, 214),
    );
  }

  @override
  bool shouldRepaint(_HandPainter oldDelegate) => false;
}

class _CornersPainter extends CustomPainter {
  const _CornersPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 14.0;
    const arm = 22.0;
    final paint = Paint()
      ..color = HeritageColors.ritualGoldSoft.withValues(alpha: .85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final l = inset, t = inset, r = size.width - inset, b = size.height - inset;
    void corner(double x, double y, double dx, double dy) => canvas.drawPath(
      Path()
        ..moveTo(x + dx * arm, y)
        ..lineTo(x, y)
        ..lineTo(x, y + dy * arm),
      paint,
    );
    corner(l, t, 1, 1);
    corner(r, t, -1, 1);
    corner(l, b, 1, -1);
    corner(r, b, -1, -1);
  }

  @override
  bool shouldRepaint(_CornersPainter oldDelegate) => false;
}
