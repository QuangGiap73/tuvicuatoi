import 'package:flutter/foundation.dart';

import '../domain/pt_compass.dart';

/// Số đo hướng nhà đang chọn trên La Kinh.
@immutable
class PtMeasureState {
  const PtMeasureState({this.facingDeg = 180});

  /// Độ la bàn của mặt tiền, 0 ≤ độ < 360 (Bắc = 0, theo chiều kim đồng hồ).
  final double facingDeg;

  /// Đọc 24 Sơn tại chỗ cho số đo này.
  PtCompassReading get reading => PtCompassReading.at(facingDeg);

  @override
  bool operator ==(Object other) =>
      other is PtMeasureState && other.facingDeg == facingDeg;

  @override
  int get hashCode => facingDeg.hashCode;
}
