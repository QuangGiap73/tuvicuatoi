import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_format.dart';
import '../../domain/pt_mountains.dart';
import '../../domain/pt_stars.dart';
import 'pt_dial_geometry.dart';

/// Mặt La Kinh tĩnh (không đổi khi kéo): đặt trong `RepaintBoundary` riêng nên
/// chỉ vẽ một lần cho mỗi cỡ + chiều, phần chuyển động nằm ở lớp phủ.
class PtDialFacePainter extends CustomPainter {
  const PtDialFacePainter({required this.northTop});

  final bool northTop;

  static const rimLight = Color(0xFFF3DC9B);
  static const rimDark = Color(0xFF9A7234);
  static const ringDegree = Color(0xFFF2E3BC);
  static const ringMountain = Color(0xFFFBF1D6);
  static const ringTrigram = Color(0xFFFFF8E6);
  static const line = Color(0xFFC9A35B);

  @override
  void paint(Canvas canvas, Size size) {
    final g = PtDialGeometry(size.shortestSide, northTop: northTop);
    final c = g.center;

    // Viền vàng ngoài.
    canvas.drawCircle(
      c,
      g.body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [rimLight, rimDark, rimLight],
        ).createShader(Rect.fromCircle(center: c, radius: g.body)),
    );
    canvas.drawCircle(c, g.degreeOuter, Paint()..color = ringDegree);
    canvas.drawCircle(c, g.degreeInner, Paint()..color = ringMountain);
    canvas.drawCircle(c, g.mountainInner, Paint()..color = ringTrigram);

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = line;
    for (final r in [
      g.degreeOuter,
      g.degreeInner,
      g.mountainInner,
      g.trigramInner,
    ]) {
      canvas.drawCircle(c, r, stroke);
    }

    _ticks(canvas, g);
    _mountains(canvas, g, stroke);
    _trigrams(canvas, g, stroke);
    _cardinals(canvas, g);
  }

  void _ticks(Canvas canvas, PtDialGeometry g) {
    final thin = Paint()
      ..strokeWidth = 0.8
      ..color = PtDialFacePainter.rimDark.withValues(alpha: 0.7);
    final bold = Paint()
      ..strokeWidth = 1.4
      ..color = PtDialFacePainter.rimDark;
    for (var deg = 0; deg < 360; deg += 5) {
      final major = deg % 30 == 0;
      final len = (g.degreeOuter - g.degreeInner) * (major ? 0.42 : 0.24);
      canvas.drawLine(
        g.point(deg.toDouble(), g.degreeOuter),
        g.point(deg.toDouble(), g.degreeOuter - len),
        major ? bold : thin,
      );
      if (major && deg != 0) {
        _label(
          canvas,
          g,
          '$deg°',
          deg.toDouble(),
          (g.degreeOuter + g.degreeInner) / 2 - len * 0.35,
          size: g.size * 0.028,
          color: HeritageColors.inkMuted,
        );
      }
    }
  }

  void _mountains(Canvas canvas, PtDialGeometry g, Paint stroke) {
    for (final m in ptMountains) {
      // Vạch ngăn nằm ở ranh giữa hai Sơn (lệch -7,5°).
      canvas.drawLine(
        g.point(m.centerDeg - 7.5, g.degreeInner),
        g.point(m.centerDeg - 7.5, g.mountainInner),
        stroke,
      );
      final mid = (g.degreeInner + g.mountainInner) / 2;
      _label(
        canvas,
        g,
        m.name,
        m.centerDeg,
        mid,
        size: g.size * 0.03,
        color: HeritageColors.ink,
        weight: FontWeight.w600,
      );
    }
  }

  void _trigrams(Canvas canvas, PtDialGeometry g, Paint stroke) {
    for (final e in ptPalaceCenterDeg.entries) {
      final deg = e.value.toDouble();
      canvas.drawLine(
        g.point(deg - 22.5, g.mountainInner),
        g.point(deg - 22.5, g.trigramInner),
        stroke,
      );
      final mid = (g.mountainInner + g.trigramInner) / 2;
      _symbol(canvas, g, e.key, deg, mid + g.size * 0.02);
      _label(
        canvas,
        g,
        e.key,
        deg,
        mid - g.size * 0.028,
        size: g.size * 0.03,
        color: HeritageColors.ink,
        weight: FontWeight.w700,
      );
    }
  }

  /// Ba vạch của quái, xoay theo hướng nan quạt (đọc xuôi theo bán kính).
  void _symbol(
    Canvas canvas,
    PtDialGeometry g,
    String name,
    double deg,
    double r,
  ) {
    final lines = ptTrigramLines[name];
    if (lines == null) return;
    final w = g.size * 0.08;
    final gap = g.size * 0.011;
    final t = g.size * 0.0065;
    final paint = Paint()..color = HeritageColors.ink;
    canvas.save();
    final p = g.point(deg, r);
    canvas.translate(p.dx, p.dy);
    final a = g.screenAngle(deg);
    canvas.rotate(a + (_flip(deg, g) ? math.pi : 0));
    for (var i = 0; i < 3; i++) {
      // i = 0 là vạch dưới cùng (gần tâm).
      final y = (1 - i) * (t + gap);
      final solid = lines[i];
      if (solid) {
        canvas.drawRect(
          Rect.fromCenter(center: Offset(0, y), width: w, height: t),
          paint,
        );
      } else {
        final seg = (w - gap * 1.4) / 2;
        for (final s in [-1.0, 1.0]) {
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(s * (seg + gap * 1.4) / 2, y),
              width: seg,
              height: t,
            ),
            paint,
          );
        }
      }
    }
    canvas.restore();
  }

  void _cardinals(Canvas canvas, PtDialGeometry g) {
    const marks = <(double, String)>[
      (0, 'B · BẮC'),
      (90, 'Đ · ĐÔNG'),
      (180, 'N · NAM'),
      (270, 'T · TÂY'),
    ];
    for (final e in marks) {
      final p = g.point(e.$1, g.body + (g.radius - g.body) * 0.55);
      final tp = _painter(
        e.$2,
        g.size * 0.03,
        HeritageColors.ink,
        FontWeight.w700,
        letterSpacing: 0.6,
      );
      // Hai bên trái / phải: xoay dọc để chữ nằm gọn trong lề mỏng.
      final side = math.sin(g.screenAngle(e.$1));
      canvas.save();
      canvas.translate(p.dx, p.dy);
      if (side.abs() > 0.5) {
        canvas.rotate(side > 0 ? math.pi / 2 : -math.pi / 2);
      }
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
  }

  /// Chữ nằm theo bán kính; nửa dưới của mặt thì lật lại để vẫn đọc xuôi.
  static bool _flip(double deg, PtDialGeometry g) {
    final a = ((deg + g.rotationDeg) % 360 + 360) % 360;
    return a > 90 && a < 270;
  }

  void _label(
    Canvas canvas,
    PtDialGeometry g,
    String text,
    double deg,
    double r, {
    required double size,
    required Color color,
    FontWeight weight = FontWeight.w500,
    String? family,
  }) {
    final tp = _painter(text, size, color, weight, family: family);
    final p = g.point(deg, r);
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.rotate(g.screenAngle(deg) + (_flip(deg, g) ? math.pi : 0));
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  static TextPainter _painter(
    String text,
    double size,
    Color color,
    FontWeight weight, {
    String? family,
    double letterSpacing = 0,
  }) => TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontSize: size,
        color: color,
        fontWeight: weight,
        fontFamily: family ?? HeritageText.sansFamily,
        letterSpacing: letterSpacing,
        height: 1,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  bool shouldRepaint(PtDialFacePainter old) => old.northTop != northTop;
}

/// Dùng khi cần ghi độ trong nhãn trợ năng.
String ptDialSemanticValue(double deg) => '${ptFormatDeg(deg)} độ';
