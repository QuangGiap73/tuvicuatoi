import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/kd_coin_toss.dart';

/// Đồng xu cổ (Thông Bảo): mặt có chữ Dương/Âm sau khi tung, hoặc mặt "Thông
/// Bảo" trung tính khi chưa tung (không đưa ra kết quả giả).
class KdCoinFace extends StatelessWidget {
  const KdCoinFace({required this.coin, required this.diameter, super.key});

  /// `null`: mặt trung tính, chưa có kết quả.
  final KdCoin? coin;
  final double diameter;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: diameter,
    child: CustomPaint(
      painter: _CoinPainter(
        top: coin?.hanzi ?? '寶',
        bottom: coin == null ? '通' : (coin == KdCoin.yang ? 'Bảo' : 'Thông'),
        diameter: diameter,
      ),
    ),
  );
}

class _CoinPainter extends CustomPainter {
  _CoinPainter({
    required this.top,
    required this.bottom,
    required this.diameter,
  });

  final String top;
  final String bottom;
  final double diameter;

  // Chữ đồng xu chỉ bố cục một lần cho mỗi painter, không bố cục lại mỗi lần vẽ.
  late final TextPainter _topText = _layoutText(
    top,
    diameter * .5 * .36,
    serif: true,
  );
  late final TextPainter _bottomText = _layoutText(bottom, diameter * .5 * .24);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final disc = Rect.fromCircle(center: c, radius: r);
    canvas
      ..drawCircle(
        c.translate(0, r * .06),
        r,
        Paint()..color = const Color(0x66000000),
      )
      ..drawCircle(
        c,
        r,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-.3, -.35),
            colors: [Color(0xFFF3D894), Color(0xFFC9A04A), Color(0xFF8E6A26)],
            stops: [0, .62, 1],
          ).createShader(disc),
      )
      ..drawCircle(
        c,
        r * .86,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * .05
          ..color = const Color(0xFF7A5A20),
      );
    // Lỗ vuông giữa đồng.
    final hole = r * .36;
    final holeRect = Rect.fromCenter(center: c, width: hole, height: hole);
    canvas
      ..drawRect(
        holeRect.inflate(r * .035),
        Paint()..color = const Color(0xFF7A5A20),
      )
      ..drawRect(holeRect, Paint()..color = const Color(0xFF1B0F0B));
    _paintText(canvas, _topText, c.translate(0, -r * .56));
    _paintText(canvas, _bottomText, c.translate(0, r * .55));
  }

  static void _paintText(Canvas canvas, TextPainter painter, Offset center) {
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  static TextPainter _layoutText(
    String text,
    double size, {
    bool serif = false,
  }) {
    final style =
        (serif
                ? HeritageText.serif(size: 12, color: const Color(0xFF4A3010))
                : HeritageText.sans(
                    size: 12,
                    weight: 600,
                    color: const Color(0xFF4A3010),
                  ))
            .copyWith(fontSize: size, fontFamilyFallback: const ['Signs']);
    return TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  bool shouldRepaint(_CoinPainter old) =>
      old.top != top || old.bottom != bottom || old.diameter != diameter;
}

/// Một đồng xu xoay và nảy theo [animation] (0 → 1), rơi xuống với mặt
/// [result]. Nửa vòng xoay "ngửa" hiện [result], nửa kia hiện mặt trung tính
/// nên đồng xu lật nhìn tự nhiên và kết thúc đúng mặt kết quả.
class KdCoinFlip extends StatelessWidget {
  const KdCoinFlip({
    required this.animation,
    required this.index,
    required this.result,
    required this.diameter,
    super.key,
  });

  final Animation<double> animation;
  final int index;
  final KdCoin? result;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    // Mỗi mặt đồng xu là một lớp vẽ riêng, vẽ một lần: khi xoay chỉ lật lớp
    // đã có sẵn, không vẽ lại gradient và chữ ở mỗi khung hình.
    final front = RepaintBoundary(
      child: KdCoinFace(coin: result, diameter: diameter),
    );
    final back = RepaintBoundary(
      child: KdCoinFace(coin: null, diameter: diameter),
    );
    return AnimatedBuilder(
      animation: animation,
      child: front,
      builder: (context, child) {
        final t = animation.value;
        if (t <= 0 || t >= 1) return child!;
        final local = ((t - index * .06) / .82).clamp(0.0, 1.0);
        final angle =
            Curves.easeOutCubic.transform(local) * 2 * math.pi * (3 + index);
        final lift = math.sin(math.pi * local) * diameter * .85;
        final showFront = math.cos(angle) >= 0;
        return Transform.translate(
          offset: Offset(0, -lift),
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, .0018)
              ..rotateX(angle),
            // Cả hai mặt luôn có mặt trong cây, chỉ ẩn / hiện: lớp đã vẽ của
            // mặt kia được giữ nguyên nên lật qua lại không phải vẽ lại.
            child: Stack(
              children: [
                Offstage(offstage: !showFront, child: child),
                Offstage(offstage: showFront, child: back),
              ],
            ),
          ),
        );
      },
    );
  }
}
