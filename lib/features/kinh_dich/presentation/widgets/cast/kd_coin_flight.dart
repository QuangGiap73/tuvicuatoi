import 'package:flutter/widgets.dart';

import 'kd_coin_painter.dart';
import 'kd_coin_pose.dart';
import 'kd_coin_side.dart';
import 'kd_coin_sprites.dart';

/// Vẽ một đồng xu đang bay và lật theo [animation] (0 → 1), rơi xuống với mặt
/// [faceUp].
///
/// Không dựng lại widget và không bố cục lại ở mỗi khung hình: chỉ `repaint` rồi
/// vẽ một ảnh dựng sẵn ([KdCoinSprites]) qua ma trận xoay. Nhờ vậy cả lần tung
/// (3 đồng xu, ~1 giây) nhẹ hơn nhiều so với vẽ lại từng nét của đồng xu.
class KdCoinFlightPainter extends CustomPainter {
  KdCoinFlightPainter({
    required this.animation,
    required this.index,
    required this.faceUp,
    required this.diameter,
    required this.ratio,
  }) : super(repaint: animation);

  final Animation<double> animation;

  /// Thứ tự đồng xu (0..2): quyết định độ trễ và số vòng quay.
  final int index;

  /// Mặt hướng lên khi đồng xu rơi xong.
  final KdCoinSide faceUp;
  final double diameter;

  /// Tỉ lệ điểm ảnh của màn hình, để ảnh dựng sẵn sắc như vẽ trực tiếp.
  final double ratio;

  static final _brush = Paint()..filterQuality = FilterQuality.medium;

  // Dùng khi thiết bị không dựng được ảnh: vẽ trực tiếp, bố cục chữ một lần.
  late final _live = {
    for (final s in KdCoinSide.values)
      s: KdCoinPainter(side: s, diameter: diameter),
  };

  @override
  void paint(Canvas canvas, Size size) {
    final pose = KdCoinPose.at(
      animation.value,
      index: index,
      diameter: diameter,
    );
    final side = pose.showsResult ? faceUp : faceUp.opposite;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2 - pose.lift)
      ..transform(pose.matrix.storage);
    final sprite = KdCoinSprites.of(side, diameter, ratio);
    if (sprite == null) {
      canvas.translate(-diameter / 2, -diameter / 2);
      _live[side]!.paint(canvas, Size.square(diameter));
    } else {
      canvas.drawImageRect(
        sprite,
        Rect.fromLTWH(0, 0, sprite.width.toDouble(), sprite.height.toDouble()),
        Rect.fromCenter(center: Offset.zero, width: diameter, height: diameter),
        _brush,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(KdCoinFlightPainter old) =>
      old.animation != animation ||
      old.index != index ||
      old.faceUp != faceUp ||
      old.diameter != diameter ||
      old.ratio != ratio;
}
