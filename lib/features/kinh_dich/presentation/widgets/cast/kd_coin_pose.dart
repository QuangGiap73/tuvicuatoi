import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Tư thế của một đồng xu đang tung ở thời điểm [t] của lần tung (0 → 1).
///
/// Ba đồng xu bay lệch nhau một nhịp ngắn ([stagger]) và mỗi đồng quay nhiều
/// vòng hơn đồng trước, nên trông tự nhiên chứ không đồng loạt như một khối.
/// Đồng xu quay quanh trục ngang nên nửa vòng "ngửa" cho thấy mặt kết quả và
/// nửa kia cho thấy mặt đối diện; kết thúc luôn là một số nguyên vòng quay nên
/// đồng xu rơi đúng mặt kết quả.
class KdCoinPose {
  const KdCoinPose._({required this.angle, required this.lift});

  /// Tư thế của đồng xu thứ [index] (0..2) có đường kính [diameter].
  factory KdCoinPose.at(
    double t, {
    required int index,
    required double diameter,
  }) {
    final local = ((t - index * stagger) / span).clamp(0.0, 1.0);
    return KdCoinPose._(
      angle: Curves.easeOutCubic.transform(local) * 2 * math.pi * (3 + index),
      lift: math.sin(math.pi * local) * diameter * liftRatio,
    );
  }

  /// Mỗi đồng xu xuất phát muộn hơn đồng trước chừng này (phần của cả lần tung).
  static const stagger = .06;

  /// Phần của lần tung mà một đồng xu thực sự bay; đồng cuối vẫn kịp rơi.
  static const span = .82;

  /// Độ nảy lên cao nhất so với đường kính.
  static const liftRatio = .85;

  /// Góc xoay quanh trục ngang (radian).
  final double angle;

  /// Độ nảy lên khỏi vị trí nằm yên (dp).
  final double lift;

  /// `true`: đang quay mặt kết quả về phía người xem.
  bool get showsResult => math.cos(angle) >= 0;

  /// Ma trận xoay có phối cảnh nhẹ, tính quanh tâm đồng xu.
  Matrix4 get matrix => Matrix4.identity()
    ..setEntry(3, 2, .0018)
    ..rotateX(angle);
}
