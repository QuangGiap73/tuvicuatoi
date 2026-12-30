import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_format.dart';

/// La bàn nhỏ đo phòng, vẽ trên khung 220 × 220 rồi co theo kích thước thật.
const _design = 220.0;
const _center = Offset(110, 110);

/// Mặt tĩnh: viền gỗ, nền giấy, 24 vạch 15° và 8 hướng viết tắt.
class PtRoomDialFacePainter extends CustomPainter {
  const PtRoomDialFacePainter();

  static final _rim = Paint()..color = const Color(0xFF5C3B1E);
  static final _rimEdge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5
    ..color = const Color(0xFFC9A35B);
  static final _face = Paint()
    ..shader = const RadialGradient(
      colors: [Color(0xFFFFFDF6), Color(0xFFF4E4C0), Color(0xFFDEC28A)],
      stops: [0, 0.78, 1],
    ).createShader(Rect.fromCircle(center: _center, radius: 96));
  static final _faceEdge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2
    ..color = const Color(0xFFA67C3D);
  static final _inner = Paint()..color = const Color(0xFFFFFDF8);
  static final _innerEdge = Paint()
    ..style = PaintingStyle.stroke
    ..color = const Color(0xFFD4B67E);
  static final _tickMajor = Paint()
    ..strokeWidth = 1.6
    ..color = const Color(0xFF7D1E16);
  static final _tickMinor = Paint()
    ..strokeWidth = 0.9
    ..color = const Color(0xFF8C7046);

  static Offset _point(double deg, double r) {
    final a = deg * math.pi / 180;
    return _center + Offset(math.sin(a) * r, -math.cos(a) * r);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _design);
    canvas.drawCircle(_center, 104, _rim);
    canvas.drawCircle(_center, 104, _rimEdge);
    canvas.drawCircle(_center, 96, _face);
    canvas.drawCircle(_center, 96, _faceEdge);
    canvas.drawCircle(_center, 66, _inner);
    canvas.drawCircle(_center, 66, _innerEdge);
    for (var deg = 0; deg < 360; deg += 15) {
      final major = deg % 45 == 0;
      canvas.drawLine(
        _point(deg.toDouble(), major ? 86 : 90),
        _point(deg.toDouble(), 95),
        major ? _tickMajor : _tickMinor,
      );
    }
    for (var i = 0; i < ptDirectionShort.length; i++) {
      final cardinal = i.isEven;
      final text = TextPainter(
        text: TextSpan(
          text: ptDirectionShort[i],
          style: TextStyle(
            fontFamily: HeritageText.sansFamily,
            fontSize: cardinal ? 13 : 11,
            fontWeight: cardinal ? FontWeight.w800 : FontWeight.w600,
            color: i == 0 ? const Color(0xFF7D1E16) : const Color(0xFF3A2818),
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final p = _point(i * 45, 76);
      text.paint(canvas, p - Offset(text.width / 2, text.height / 2));
      text.dispose();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PtRoomDialFacePainter oldDelegate) => false;
}

/// Kim chỉ lên trên (0°); xoay bằng ma trận nên không phải vẽ lại.
class PtRoomNeedlePainter extends CustomPainter {
  const PtRoomNeedlePainter();

  static final _head = Paint()..color = const Color(0xFF9B2219);
  static final _tail = Paint()
    ..color = const Color(0xFF4A3423)
    ..strokeWidth = 2;
  static final _headPath = Path()
    ..moveTo(110, 48)
    ..lineTo(104.5, 76)
    ..lineTo(115.5, 76)
    ..close();
  static final _tailPath = Path()
    ..moveTo(110, 166)
    ..lineTo(106, 150)
    ..lineTo(114, 150)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _design);
    canvas.drawLine(const Offset(110, 74), const Offset(110, 156), _tail);
    canvas.drawPath(_headPath, _head);
    canvas.drawPath(_tailPath, _tail);
    canvas.restore();
  }

  @override
  bool shouldRepaint(PtRoomNeedlePainter oldDelegate) => false;
}
