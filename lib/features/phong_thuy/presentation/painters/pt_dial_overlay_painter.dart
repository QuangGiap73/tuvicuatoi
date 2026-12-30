import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_compass.dart';
import '../../domain/pt_stars.dart';
import 'pt_dial_geometry.dart';

/// Lớp chuyển động của La Kinh: tô Sơn hướng (đỏ son) và Sơn tọa (xanh rêu),
/// tô nhạt hai quái chứa chúng, và kim chỉ. Chỉ lớp này vẽ lại khi kéo.
class PtDialOverlayPainter extends CustomPainter {
  const PtDialOverlayPainter({
    required this.facingDeg,
    required this.reading,
    required this.northTop,
  });

  final double facingDeg;
  final PtCompassReading reading;
  final bool northTop;

  static const facingColor = HeritageColors.crimson;
  static const sittingColor = Color(0xFF2F5D45);
  static const _facingPalace = Color(0x55E8847A);
  static const _sittingPalace = Color(0x5578B590);

  static final _fill = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final g = PtDialGeometry(size.shortestSide, northTop: northTop);
    _palace(canvas, g, reading.facing.palace, _facingPalace);
    _palace(canvas, g, reading.sitting.palace, _sittingPalace);
    _mountain(
      canvas,
      g,
      reading.facing.centerDeg,
      reading.facing.name,
      facingColor,
    );
    _mountain(
      canvas,
      g,
      reading.sitting.centerDeg,
      reading.sitting.name,
      sittingColor,
    );
    _needle(canvas, g);
  }

  Path _wedge(
    PtDialGeometry g,
    double fromDeg,
    double toDeg,
    double inner,
    double outer,
  ) {
    final start = (fromDeg + g.rotationDeg - 90) * math.pi / 180;
    final sweep = (toDeg - fromDeg) * math.pi / 180;
    final outerRect = Rect.fromCircle(center: g.center, radius: outer);
    final innerRect = Rect.fromCircle(center: g.center, radius: inner);
    return Path()
      ..arcTo(outerRect, start, sweep, true)
      ..arcTo(innerRect, start + sweep, -sweep, false)
      ..close();
  }

  void _palace(Canvas canvas, PtDialGeometry g, String palace, Color color) {
    final center = ptPalaceCenterDeg[palace];
    if (center == null) return;
    canvas.drawPath(
      _wedge(g, center - 22.5, center + 22.5, g.trigramInner, g.mountainInner),
      _fill..color = color,
    );
  }

  void _mountain(
    Canvas canvas,
    PtDialGeometry g,
    double center,
    String name,
    Color color,
  ) {
    canvas.drawPath(
      _wedge(g, center - 7.5, center + 7.5, g.mountainInner, g.degreeInner),
      _fill..color = color,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: name,
        style: TextStyle(
          fontSize: g.size * 0.03,
          fontWeight: FontWeight.w700,
          color: HeritageColors.onCrimson,
          fontFamily: HeritageText.sansFamily,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final r = (g.degreeInner + g.mountainInner) / 2;
    final p = g.point(center, r);
    final a = g.screenAngle(center);
    final a360 = ((center + g.rotationDeg) % 360 + 360) % 360;
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.rotate(a + (a360 > 90 && a360 < 270 ? math.pi : 0));
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  void _needle(Canvas canvas, PtDialGeometry g) {
    final tip = g.point(facingDeg, g.mountainInner * 0.98);
    final tail = g.point(facingDeg + 180, g.mountainInner * 0.98);
    final half = g.size * 0.014;
    Path kite(Offset to, double deg) {
      final left = g.point(deg - 90, half);
      final right = g.point(deg + 90, half);
      return Path()
        ..moveTo(to.dx, to.dy)
        ..lineTo(left.dx, left.dy)
        ..lineTo(right.dx, right.dy)
        ..close();
    }

    canvas.drawPath(kite(tip, facingDeg), _fill..color = facingColor);
    canvas.drawPath(
      kite(tail, facingDeg + 180),
      _fill..color = const Color(0xFF2A2A2A),
    );
    canvas.drawCircle(
      g.center,
      g.size * 0.014,
      _fill..color = HeritageColors.gold,
    );
  }

  @override
  bool shouldRepaint(PtDialOverlayPainter old) =>
      old.facingDeg != facingDeg || old.northTop != northTop;
}
