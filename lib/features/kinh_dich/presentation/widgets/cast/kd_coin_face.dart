import 'package:flutter/material.dart';

import '../../../domain/kd_coin_toss.dart';
import 'kd_coin_flight.dart';
import 'kd_coin_painter.dart';
import 'kd_coin_side.dart';
import 'kd_coin_sprites.dart';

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
///
/// Nằm yên thì vẽ nét vector sắc nhất; đang bay thì vẽ ảnh dựng sẵn của hai mặt
/// ([KdCoinFlightPainter]). Hai trạng thái đổi cho nhau chỉ hai lần mỗi lượt
/// tung (lúc bắt đầu và lúc rơi xong), giữa chừng không dựng lại gì cả. Toàn bộ
/// nằm trong một lớp vẽ riêng nên đồng xu chuyển động không làm khung nền tối
/// bao quanh phải vẽ lại.
class KdCoinFlip extends StatefulWidget {
  const KdCoinFlip({
    required this.animation,
    required this.index,
    required this.result,
    required this.diameter,
    super.key,
  });

  final Animation<double> animation;

  /// Thứ tự đồng xu (0..2).
  final int index;
  final KdCoin? result;
  final double diameter;

  @override
  State<KdCoinFlip> createState() => _KdCoinFlipState();
}

class _KdCoinFlipState extends State<KdCoinFlip> {
  late bool _flying = widget.animation.isAnimating;

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_onStatus);
  }

  @override
  void didUpdateWidget(KdCoinFlip old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      old.animation.removeStatusListener(_onStatus);
      widget.animation.addStatusListener(_onStatus);
      _flying = widget.animation.isAnimating;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Dựng sẵn ảnh hai mặt lúc rảnh (sau khung hình đầu) để lần tung đầu tiên
    // không bị khựng.
    final diameter = widget.diameter;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    if (!KdCoinSprites.isReady(diameter, ratio)) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => KdCoinSprites.warmUp(diameter, ratio),
      );
    }
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_onStatus);
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    final flying =
        status == AnimationStatus.forward || status == AnimationStatus.reverse;
    if (flying != _flying && mounted) setState(() => _flying = flying);
  }

  @override
  Widget build(BuildContext context) {
    final faceUp = KdCoinSide.of(widget.result);
    return RepaintBoundary(
      child: _flying
          ? CustomPaint(
              size: Size.square(widget.diameter),
              painter: KdCoinFlightPainter(
                animation: widget.animation,
                index: widget.index,
                faceUp: faceUp,
                diameter: widget.diameter,
                ratio: MediaQuery.devicePixelRatioOf(context),
              ),
            )
          : KdCoinFace(side: faceUp, diameter: widget.diameter),
    );
  }
}
