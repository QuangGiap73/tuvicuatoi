import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Vạch tiến độ cuộn 2.5px dưới thanh công cụ (đỏ son → vàng đồng). Chỉ vạch
/// này vẽ lại khi cuộn: [progress] là `ValueListenable` nên không dựng lại
/// widget nào.
class ReaderProgressLine extends StatelessWidget {
  const ReaderProgressLine({
    required this.progress,
    required this.trackColor,
    super.key,
  });

  final ValueListenable<double> progress;
  final Color trackColor;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SizedBox(
      height: 2.5,
      width: double.infinity,
      child: CustomPaint(painter: _LinePainter(progress, trackColor)),
    ),
  );
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.progress, this.trackColor) : super(repaint: progress);

  final ValueListenable<double> progress;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = trackColor);
    final width = size.width * progress.value.clamp(0.0, 1.0);
    if (width <= 0) return;
    final rect = Rect.fromLTWH(0, 0, width, size.height);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF7D1E16), Color(0xFFC9A35B)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.progress != progress || old.trackColor != trackColor;
}
