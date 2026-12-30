import 'package:flutter/material.dart';

import '../../theme/heritage_tokens.dart';

/// Một hào để vẽ: vạch liền (dương) hoặc đứt (âm), có thể là hào động.
@immutable
class YaoMark {
  const YaoMark({required this.isYang, this.isMoving = false});

  /// Từ giá trị gieo 6/7/8/9.
  factory YaoMark.fromValue(int value) => YaoMark(
    isYang: value == 7 || value == 9,
    isMoving: value == 6 || value == 9,
  );

  final bool isYang;
  final bool isMoving;
}

/// Các hào của một quẻ từ chuỗi bit (hào 1 trước, "1" = dương) và danh sách
/// hào động (1..6).
List<YaoMark> yaoMarksFromBits(String bits, {Iterable<int> moving = const []}) {
  final movingSet = moving.toSet();
  return [
    for (var i = 0; i < bits.length; i++)
      YaoMark(isYang: bits[i] == '1', isMoving: movingSet.contains(i + 1)),
  ];
}

/// Vẽ một hào trong [rect]. Hào động tô màu [movingColor] và có dấu ○ (lão
/// dương) hoặc × (lão âm) ở bên phải theo quy ước cổ pháp.
void paintYao(
  Canvas canvas,
  Rect rect,
  YaoMark yao, {
  required Color color,
  required Color movingColor,
  bool reserveMark = false,
}) {
  final paint = Paint()
    ..color = yao.isMoving ? movingColor : color
    ..strokeCap = StrokeCap.round
    ..strokeWidth = rect.height
    ..style = PaintingStyle.stroke;
  final y = rect.center.dy;
  final r = rect.height / 2;
  // Chừa chỗ bên phải cho dấu động để hào không bị lệch.
  final markRoom = yao.isMoving || reserveMark ? rect.height * 2.2 : 0.0;
  final left = rect.left + r;
  final right = rect.right - r - markRoom;
  if (yao.isYang) {
    canvas.drawLine(Offset(left, y), Offset(right, y), paint);
  } else {
    final gap = (right - left) * .14;
    final mid = (left + right) / 2;
    canvas.drawLine(Offset(left, y), Offset(mid - gap, y), paint);
    canvas.drawLine(Offset(mid + gap, y), Offset(right, y), paint);
  }
  if (yao.isMoving) {
    final cx = rect.right - rect.height * .9;
    final m = Paint()
      ..color = movingColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = (rect.height * .28).clamp(1.2, 3.0);
    if (yao.isYang) {
      canvas.drawCircle(Offset(cx, y), rect.height * .5, m);
    } else {
      final d = rect.height * .36;
      canvas
        ..drawLine(Offset(cx - d, y - d), Offset(cx + d, y + d), m)
        ..drawLine(Offset(cx - d, y + d), Offset(cx + d, y - d), m);
    }
  }
}

/// Hình một quẻ: 6 hào xếp từ dưới (hào 1) lên trên (hào 6). Hào còn thiếu
/// (`null`) vẽ mờ dạng nét đứt để thấy chỗ sẽ gieo.
class HexagramGlyph extends StatelessWidget {
  const HexagramGlyph({
    required this.yaos,
    this.width = 64,
    this.yaoHeight = 6,
    this.gap = 5,
    this.color = HeritageColors.ink,
    this.movingColor = HeritageColors.crimson,
    this.semanticsLabel,
    this.isolate = true,
    this.alignMarks = false,
    super.key,
  });

  /// Hào 1 trước. Có thể ít hơn 6 (gieo dở); phần thiếu vẽ mờ.
  final List<YaoMark?> yaos;
  final double width;
  final double yaoHeight;
  final double gap;
  final Color color;
  final Color movingColor;
  final String? semanticsLabel;

  /// : không tạo lớp vẽ riêng. Dùng khi đặt hàng chục hình quẻ trong một
  /// khối đã có lớp vẽ chung (ma trận 8×8), tránh 64 lớp nhỏ.
  final bool isolate;

  /// Có hào động thì chừa chỗ dấu ○ / × ở bên phải của MỌI hào, để các hào dài
  /// bằng nhau và thân hình quẻ cân đối (dấu động nằm ngoài thân).
  final bool alignMarks;

  double get height => yaoHeight * 6 + gap * 5;

  @override
  Widget build(BuildContext context) {
    final paint = CustomPaint(
      size: Size(width, height),
      painter: _GlyphPainter(
        yaos,
        yaoHeight,
        gap,
        color,
        movingColor,
        alignMarks && yaos.any((y) => y?.isMoving ?? false),
      ),
    );
    return Semantics(
      image: true,
      label: semanticsLabel,
      excludeSemantics: semanticsLabel != null,
      child: isolate ? RepaintBoundary(child: paint) : paint,
    );
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(
    this.yaos,
    this.yaoHeight,
    this.gap,
    this.color,
    this.moving,
    this.reserveMark,
  );

  final List<YaoMark?> yaos;
  final double yaoHeight;
  final double gap;
  final Color color;
  final Color moving;
  final bool reserveMark;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 6; i++) {
      // Hào 1 ở dưới cùng.
      final top = (5 - i) * (yaoHeight + gap);
      final rect = Rect.fromLTWH(0, top, size.width, yaoHeight);
      final yao = i < yaos.length ? yaos[i] : null;
      if (yao == null) {
        final dash = Paint()
          ..color = color.withValues(alpha: .22)
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round;
        for (var x = rect.left; x < rect.right - 4; x += 9) {
          canvas.drawLine(
            Offset(x, rect.center.dy),
            Offset(x + 4, rect.center.dy),
            dash,
          );
        }
      } else {
        paintYao(
          canvas,
          rect,
          yao,
          color: color,
          movingColor: moving,
          reserveMark: reserveMark,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.color != color ||
      old.moving != moving ||
      old.yaoHeight != yaoHeight ||
      old.gap != gap ||
      old.reserveMark != reserveMark ||
      !_same(old.yaos, yaos);

  static bool _same(List<YaoMark?> a, List<YaoMark?> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i]?.isYang != b[i]?.isYang || a[i]?.isMoving != b[i]?.isMoving) {
        return false;
      }
    }
    return true;
  }
}

/// Một hào đơn (dùng trong bảng 6 hào đang lập).
class YaoBar extends StatelessWidget {
  const YaoBar({
    required this.yao,
    this.width = 90,
    this.height = 7,
    this.color = HeritageColors.ink,
    this.movingColor = HeritageColors.crimson,
    super.key,
  });

  final YaoMark yao;
  final double width;
  final double height;
  final Color color;
  final Color movingColor;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(width, height),
      painter: _BarPainter(yao, color, movingColor),
    ),
  );
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.yao, this.color, this.moving);

  final YaoMark yao;
  final Color color;
  final Color moving;

  @override
  void paint(Canvas canvas, Size size) => paintYao(
    canvas,
    Offset.zero & size,
    yao,
    color: color,
    movingColor: moving,
  );

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.yao.isYang != yao.isYang ||
      old.yao.isMoving != yao.isMoving ||
      old.color != color ||
      old.moving != moving;
}
