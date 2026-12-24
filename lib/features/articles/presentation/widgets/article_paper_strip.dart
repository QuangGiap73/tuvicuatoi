import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../state/article_paper.dart';

/// Phần nào của tờ giấy: đầu (bo góc trên), thân (chỉ viền hai bên), cuối (bo
/// góc dưới). Bài dài được dựng dần theo từng khối nên tờ giấy cũng được ghép
/// từ các dải liền nhau thay vì một khung 9 mảnh cao hàng nghìn điểm ảnh.
enum PaperPart { head, middle, foot }

/// Một dải của tờ giấy bài đọc.
class ArticlePaperStrip extends StatelessWidget {
  const ArticlePaperStrip({
    required this.paper,
    required this.part,
    required this.child,
    super.key,
  });

  final ArticlePaper paper;
  final PaperPart part;
  final Widget child;

  static Color fillOf(ArticlePaper paper) => switch (paper) {
    ArticlePaper.giayDo => const Color(0xFFFAEFD6),
    ArticlePaper.giayNga => const Color(0xFFFFFCF4),
  };

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _PaperPainter(fillOf(paper), part), child: child);
}

class _PaperPainter extends CustomPainter {
  _PaperPainter(this.fill, this.part);

  final Color fill;
  final PaperPart part;

  static const _radius = 24.0;
  static const _inset = .7; // nửa bề dày nét viền để nét không bị cắt

  @override
  void paint(Canvas canvas, Size size) {
    final top = part == PaperPart.head ? _radius : 0.0;
    final bottom = part == PaperPart.foot ? _radius : 0.0;
    final rect = Rect.fromLTWH(
      _inset,
      part == PaperPart.head ? _inset : -1,
      size.width - _inset * 2,
      size.height -
          (part == PaperPart.head ? _inset : -1) -
          (part == PaperPart.foot ? _inset : -1),
    );
    final shape = RRect.fromRectAndCorners(
      rect,
      topLeft: Radius.circular(top),
      topRight: Radius.circular(top),
      bottomLeft: Radius.circular(bottom),
      bottomRight: Radius.circular(bottom),
    );
    canvas.drawRRect(shape, Paint()..color = fill);
    // Viền vàng: chỉ vẽ các cạnh thuộc về dải này (đầu không có cạnh dưới,
    // cuối không có cạnh trên) để các dải nối liền nhau.
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = HeritageColors.gold;
    final path = Path();
    switch (part) {
      case PaperPart.head:
        path
          ..moveTo(rect.left, rect.bottom + 1)
          ..lineTo(rect.left, rect.top + top)
          ..arcToPoint(
            Offset(rect.left + top, rect.top),
            radius: Radius.circular(top),
          )
          ..lineTo(rect.right - top, rect.top)
          ..arcToPoint(
            Offset(rect.right, rect.top + top),
            radius: Radius.circular(top),
          )
          ..lineTo(rect.right, rect.bottom + 1);
      case PaperPart.middle:
        path
          ..moveTo(rect.left, rect.top)
          ..lineTo(rect.left, rect.bottom)
          ..moveTo(rect.right, rect.top)
          ..lineTo(rect.right, rect.bottom);
      case PaperPart.foot:
        path
          ..moveTo(rect.left, rect.top)
          ..lineTo(rect.left, rect.bottom - bottom)
          ..arcToPoint(
            Offset(rect.left + bottom, rect.bottom),
            radius: Radius.circular(bottom),
            clockwise: false,
          )
          ..lineTo(rect.right - bottom, rect.bottom)
          ..arcToPoint(
            Offset(rect.right, rect.bottom - bottom),
            radius: Radius.circular(bottom),
            clockwise: false,
          )
          ..lineTo(rect.right, rect.top);
    }
    canvas.drawPath(path, border);
  }

  @override
  bool shouldRepaint(_PaperPainter old) => old.fill != fill || old.part != part;
}
