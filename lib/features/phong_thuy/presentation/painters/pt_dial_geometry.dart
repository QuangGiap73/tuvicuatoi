import 'dart:math' as math;
import 'dart:ui';

/// Hình học dùng chung của mặt La Kinh: nửa kính 1 = rìa ngoài của khối la bàn.
/// Từ ngoài vào: viền vàng → vòng độ 360° → vòng 24 Sơn → vòng 8 quái → tâm tối.
class PtDialGeometry {
  const PtDialGeometry(this.size, {required this.northTop});

  final double size;

  /// Bắc ở đỉnh (kiến trúc) hay Nam ở đỉnh (cổ học Lạc Thư).
  final bool northTop;

  double get radius => size / 2;
  Offset get center => Offset(radius, radius);

  /// Bán kính các vòng, tính theo nửa kính tổng.
  double get body => radius * 0.86;
  double get degreeOuter => body * 0.97;
  double get degreeInner => body * 0.83;
  double get mountainInner => body * 0.64;
  double get trigramInner => body * 0.42;
  double get hub => body * 0.40;

  /// Góc xoay cả mặt (độ): Nam trên thì quay nửa vòng.
  double get rotationDeg => northTop ? 0 : 180;

  /// Góc trên màn hình (radian, 0 = đỉnh, theo chiều kim đồng hồ) của một độ la bàn.
  double screenAngle(double deg) => (deg + rotationDeg) * math.pi / 180;

  /// Điểm trên bán kính [r] tại độ la bàn [deg].
  Offset point(double deg, double r) {
    final a = screenAngle(deg);
    return center + Offset(math.sin(a) * r, -math.cos(a) * r);
  }

  /// Độ la bàn ứng với một điểm chạm trên màn hình.
  double degreeAt(Offset p) {
    final d = p - center;
    final screenDeg = math.atan2(d.dx, -d.dy) * 180 / math.pi;
    return (((screenDeg - rotationDeg) % 360) + 360) % 360;
  }
}
