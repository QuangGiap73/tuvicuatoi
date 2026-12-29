import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/kd_yarrow.dart';

/// Bó 49 cọng cỏ thi xòe quạt. Khi [animation] chạy, vẽ ba lần biến của
/// [draw]: bó tách làm hai đống rồi nhập lại, phần đã đếm bị bỏ ra (số cọng
/// giảm dần). Không có [draw] hoặc đứng yên thì vẽ đủ 49 cọng.
class KdYarrowFan extends StatelessWidget {
  const KdYarrowFan({required this.animation, required this.draw, super.key});

  final Animation<double> animation;
  final KdYarrowDraw? draw;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: const Size(double.infinity, 104),
        painter: _FanPainter(animation, draw),
      ),
    ),
  );
}

class _FanPainter extends CustomPainter {
  _FanPainter(this.animation, this.draw) : super(repaint: animation);

  final Animation<double> animation;
  final KdYarrowDraw? draw;

  static const _spread = .62; // nửa góc xòe của quạt (rad)

  static final _shadow = Paint()
    ..color = const Color(0x66000000)
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 3.6;
  static final _lightStick = Paint()
    ..color = const Color(0xFFF2D48A)
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2.6;
  static final _darkStick = Paint()
    ..color = const Color(0xFFC9A04A)
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2.6;
  static final _band = Paint()
    ..color = const Color(0xFF9E2A1F)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 7;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final d = draw;
    var total = KdYarrowDraw.stalkCount;
    var leftCount = 0;
    var spread = 0.0;
    if (d != null && t > 0 && t < 1) {
      final step = math.min(2, (t * 3).floor());
      final u = t * 3 - step;
      final change = d.changes[step];
      // Nửa đầu: chia hai đống tách ra; nửa sau: nhập lại, bỏ phần đã đếm.
      total = u < .6 ? change.before : change.after;
      leftCount = change.leftPile;
      spread = math.sin(math.pi * math.min(u / .8, 1));
    }

    final pivot = Offset(size.width / 2, size.height + 22);
    final length = math.min(size.height + 14.0, size.width * .6);
    for (var k = 0; k < total; k++) {
      final base = total == 1 ? 0.0 : -_spread + 2 * _spread * k / (total - 1);
      // Đống trái nghiêng trái, đống phải nghiêng phải khi tách.
      final tilt = spread * (k < leftCount ? -.14 : .14);
      final a = base + tilt;
      final dir = Offset(math.sin(a), -math.cos(a));
      final p0 = pivot + dir * (length * .18);
      final p1 = pivot + dir * length;
      canvas
        ..drawLine(p0.translate(1.2, 1.5), p1.translate(1.2, 1.5), _shadow)
        ..drawLine(p0, p1, k.isEven ? _lightStick : _darkStick);
    }
    // Dây đỏ buộc bó.
    canvas.drawArc(
      Rect.fromCircle(center: pivot, radius: length * .42),
      -math.pi / 2 - .5,
      1.0,
      false,
      _band,
    );
  }

  @override
  bool shouldRepaint(_FanPainter old) => old.draw != draw;
}
