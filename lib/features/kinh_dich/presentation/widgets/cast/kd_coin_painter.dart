import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import 'kd_coin_frame.dart';
import 'kd_coin_marks.dart';
import 'kd_coin_side.dart';

const _gold = Color(0xFFEBC96E);

/// Vẽ một mặt đồng tiền cổ: thân vàng sáng ở góc trên-trái và tối dần xuống
/// dưới-phải, vành nổi, lỗ vuông thủng thật có khung nổi. Mặt lưng có chữ Mãn
/// nét mảnh nổi nhẹ; mặt chữ nền nâu sẫm, "乾隆通寶" vàng nổi. Số đo lấy từ ảnh
/// mẫu của thiết kế, tính theo bán kính.
class KdCoinPainter extends CustomPainter {
  KdCoinPainter({required this.side, required this.diameter});

  final KdCoinSide side;
  final double diameter;

  // Đọc 乾隆通寶: trên, dưới, phải, trái; vị trí tính theo bán kính.
  static const _chars = [
    ('乾', Offset(0, -.6)),
    ('隆', Offset(0, .6)),
    ('通', Offset(.6, 0)),
    ('寶', Offset(-.6, 0)),
  ];

  // Bố cục chữ một lần cho mỗi painter, không bố cục lại mỗi lần vẽ.
  late final List<TextPainter> _glyphs = [
    for (final c in _chars) _layout(c.$1, diameter * .5 * .36, _gold),
  ];
  late final List<TextPainter> _shades = [
    for (final c in _chars)
      _layout(c.$1, diameter * .5 * .36, const Color(0xB3200F02)),
  ];

  bool get _isBack => side == KdCoinSide.back;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final disc = Rect.fromCircle(center: c, radius: r);
    final holePath = Path()..addRRect(kdCoinHole(c, r));
    Path round(Offset at, double radius) => Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: at, radius: radius)),
      holePath,
    );

    // Bóng đổ mềm rồi thân đồng; lỗ vuông luôn trong suốt. Với RadialGradient,
    // bán kính tính theo cạnh ngắn của khung (= 2r), nên 0.675 là 1.35r.
    canvas
      ..drawPath(
        round(c.translate(0, r * .07), r * .97),
        Paint()
          ..color = const Color(0x38000000)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .09),
      )
      ..drawPath(
        round(c, r),
        Paint()
          ..shader =
              (_isBack
                      ? const RadialGradient(
                          center: Alignment(-.45, -.5),
                          radius: .675,
                          colors: [
                            Color(0xFFE2BB5E),
                            Color(0xFFD3A647),
                            Color(0xFFB8892D),
                            Color(0xFF8A5F18),
                          ],
                          stops: [0, .35, .65, 1],
                        )
                      : const RadialGradient(
                          center: Alignment(-.35, -.4),
                          radius: .72,
                          colors: [
                            Color(0xFF8E6B2C),
                            Color(0xFF6F4D1A),
                            Color(0xFF55380F),
                            Color(0xFF442B0A),
                          ],
                          stops: [0, .45, .8, 1],
                        ))
                  .createShader(disc),
      );

    _paintRim(canvas, c, r, disc);
    paintKdCoinFrame(canvas, c, r, isBack: _isBack);
    if (_isBack) {
      _paintBack(canvas, c, r);
    } else {
      for (var i = 0; i < _chars.length; i++) {
        final at = c + _chars[i].$2 * r;
        // Chữ nổi: lớp tối lệch xuống làm bóng, lớp vàng đè lên.
        _paintText(canvas, _shades[i], at.translate(r * .022, r * .03));
        _paintText(canvas, _glyphs[i], at);
      }
    }
  }

  /// Vành: dải phẳng giữa hai đường chỉ. Mặt lưng sáng ở trên-trái và tối dần
  /// xuống dưới-phải như ánh sáng chiếu chéo.
  void _paintRim(Canvas canvas, Offset c, double r, Rect disc) {
    Paint ring(double width, List<Color> colors, [List<double>? stops]) =>
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
            stops: stops,
          ).createShader(disc);
    Paint flat(double width, Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    if (_isBack) {
      canvas
        ..drawCircle(
          c,
          r * .9225,
          ring(
            r * .095,
            const [
              Color(0xFFF8E3A4),
              Color(0xFFF4DC97),
              Color(0xFFE8C46F),
              Color(0xFFC59536),
              Color(0xFF9E6E1B),
              Color(0xFF80551A),
              Color(0xFF6A4410),
            ],
            const [0, .15, .25, .5, .75, .86, 1],
          ),
        )
        ..drawCircle(
          c,
          r * .86,
          ring(r * .016, const [Color(0xFF7A5C28), Color(0xFF57370B)]),
        )
        ..drawCircle(
          c,
          r * .985,
          ring(r * .02, const [Color(0xFFB09050), Color(0xFF623F0D)]),
        );
    } else {
      canvas
        ..drawCircle(
          c,
          r * .945,
          ring(r * .1, const [Color(0xE6E4C27A), Color(0xE6B8903E)]),
        )
        ..drawCircle(c, r * .985, flat(r * .03, const Color(0xB32A1805)))
        ..drawCircle(c, r * .893, flat(r * .026, const Color(0xB32A1805)))
        ..drawCircle(c, r * .84, flat(r * .015, _gold.withValues(alpha: .4)));
    }
  }

  /// Mặt lưng: hai cột chữ Mãn cách điệu và hai cung nhỏ trên, dưới lỗ.
  void _paintBack(Canvas canvas, Offset c, double r) {
    const arcCore = Color(0xFF8A6B30);
    final arc = Rect.fromCenter(center: c, width: r * .27, height: r * .1);
    _engrave(
      canvas,
      Path()..addArc(arc.shift(Offset(0, -r * .64)), math.pi, math.pi),
      r * .013,
      arcCore,
      r,
    );
    _engrave(
      canvas,
      Path()..addArc(arc.shift(Offset(0, r * .64)), 0, math.pi),
      r * .013,
      arcCore,
      r,
    );
    _engrave(
      canvas,
      kdManchuLeft(c.translate(-r * .6, 0), r),
      r * .021,
      const Color(0xFF86672C),
      r,
    );
    _engrave(
      canvas,
      kdManchuRight(c.translate(r * .582, 0), r),
      r * .021,
      const Color(0xFFA88A47),
      r,
    );
  }

  /// Nét nổi nhẹ, ánh sáng từ trên-trái: lõi vàng xám, bóng tối lệch xuống
  /// dưới-phải, mép sáng lệch lên trên-trái. Nét không mỏng quá một điểm ảnh
  /// để vẫn thấy được ở đồng xu nhỏ.
  void _engrave(Canvas canvas, Path path, double width, Color core, double r) {
    final w = math.max(width, .8);
    Paint pen(Color color, double scale) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas
      ..drawPath(
        path.shift(Offset(r * .009, r * .011)),
        pen(const Color(0x994D3008), 1),
      )
      ..drawPath(
        path.shift(Offset(-r * .005, -r * .006)),
        pen(const Color(0x80F2D98E), .8),
      )
      ..drawPath(path, pen(core.withValues(alpha: .95), 1));
  }

  static void _paintText(Canvas canvas, TextPainter painter, Offset center) {
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  static TextPainter _layout(String text, double size, Color color) =>
      TextPainter(
        text: TextSpan(
          text: text,
          style: HeritageText.serif(
            size: 12,
            color: color,
          ).copyWith(fontSize: size, fontFamilyFallback: const ['Signs']),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  bool shouldRepaint(KdCoinPainter old) =>
      old.side != side || old.diameter != diameter;
}
