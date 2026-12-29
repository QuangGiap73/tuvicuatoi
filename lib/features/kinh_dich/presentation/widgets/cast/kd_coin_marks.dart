import 'package:flutter/material.dart';

// Chữ Mãn trên mặt lưng đồng xu chỉ là nét cách điệu theo ảnh mẫu của thiết
// kế, không phải chữ Mãn thật. Toạ độ tính theo bán kính đồng xu (r = 1), gốc
// ở tâm cột chữ; x sang phải, y xuống dưới. Đo từ ảnh mẫu đã phóng 16 lần.

/// Cột bên trái, giống chữ "þ" có gạch ngang xuyên qua: thân cong nhẹ, vòng
/// nhỏ phía trên bên phải thân, bụng chữ D lớn phía dưới.
Path kdManchuLeft(Offset at, double r) {
  final pen = _Pen(at, r)
    // Thân đứng, võng nhẹ sang trái ở giữa.
    ..move(.023, -.309)
    ..cubic(-.032, -.13, -.032, .13, .019, .309)
    // Vòng nhỏ phía trên, khép vào gạch ngang.
    ..move(.004, -.216)
    ..cubic(.088, -.232, .131, -.186, .121, -.093)
    // Gạch ngang xuyên thân, đầu bên phải hơi vểnh.
    ..move(-.103, -.077)
    ..quad(.031, -.06, .165, -.087)
    // Bụng chữ D phía dưới, quay về chạm thân.
    ..move(.019, -.034)
    ..cubic(.108, -.041, .155, .046, .134, .124)
    ..cubic(.119, .17, .067, .191, -.012, .176);
  return pen.path;
}

/// Cột bên phải: thân cong nhẹ sang phải, hai nét cong hình chữ C nằm bên trái
/// thân (nhỏ ở trên, lớn ở dưới) và gạch ngang xuyên thân.
Path kdManchuRight(Offset at, double r) {
  final pen = _Pen(at, r)
    // Thân đứng, phồng nhẹ sang phải ở giữa.
    ..move(-.016, -.33)
    ..cubic(.033, -.15, .033, .15, -.013, .33)
    // Chữ C nhỏ phía trên, đuôi chạy vào gạch ngang.
    ..move(-.007, -.196)
    ..cubic(-.072, -.201, -.113, -.17, -.108, -.124)
    ..cubic(-.105, -.088, -.072, -.07, -.036, -.07)
    // Gạch ngang xuyên thân, đầu trái hơi chúc xuống.
    ..move(-.129, -.057)
    ..quad(-.01, -.066, .108, -.064)
    // Chữ C lớn phía dưới.
    ..move(-.003, .033)
    ..cubic(-.062, .036, -.117, .077, -.113, .139)
    ..cubic(-.11, .18, -.07, .214, -.02, .232);
  return pen.path;
}

/// Bút vẽ nét theo toạ độ tương đối so với tâm cột chữ, đơn vị là bán kính.
class _Pen {
  _Pen(this.at, this.r);

  final Offset at;
  final double r;
  final Path path = Path();

  Offset _p(double x, double y) => at + Offset(x * r, y * r);

  void move(double x, double y) {
    final o = _p(x, y);
    path.moveTo(o.dx, o.dy);
  }

  void quad(double cx, double cy, double x, double y) {
    final c = _p(cx, cy);
    final o = _p(x, y);
    path.quadraticBezierTo(c.dx, c.dy, o.dx, o.dy);
  }

  void cubic(double x1, double y1, double x2, double y2, double x, double y) {
    final a = _p(x1, y1);
    final b = _p(x2, y2);
    final o = _p(x, y);
    path.cubicTo(a.dx, a.dy, b.dx, b.dy, o.dx, o.dy);
  }
}
