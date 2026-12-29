import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/kd_coin_toss.dart';
import 'kd_coin_painter.dart';
import 'kd_coin_side.dart';

export 'kd_coin_side.dart';

/// Một mặt đồng tiền cổ Càn Long Thông Bảo (xem [KdCoinPainter]). Chưa tung thì
/// hiện mặt chữ, không đưa ra kết quả giả.
class KdCoinFace extends StatelessWidget {
  const KdCoinFace({required this.side, required this.diameter, super.key});

  final KdCoinSide side;
  final double diameter;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: diameter,
    child: CustomPaint(
      painter: KdCoinPainter(side: side, diameter: diameter),
    ),
  );
}

/// Một đồng xu xoay và nảy theo [animation] (0 → 1), rơi xuống với mặt
/// [result]. Nửa vòng xoay "ngửa" hiện mặt kết quả, nửa kia hiện mặt đối diện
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
    final faceUp = KdCoinSide.of(result);
    final front = RepaintBoundary(
      child: KdCoinFace(side: faceUp, diameter: diameter),
    );
    final back = RepaintBoundary(
      child: KdCoinFace(side: faceUp.opposite, diameter: diameter),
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
