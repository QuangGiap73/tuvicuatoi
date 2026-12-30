import 'dart:math' as math;

/// Hiệu hai góc (độ) trong khoảng [-180, 180]: dương nghĩa là [to] nằm theo
/// chiều kim đồng hồ so với [from].
double ptAngleDiff(double from, double to) {
  final d = (to - from) % 360;
  return d > 180 ? d - 360 : (d < -180 ? d + 360 : d);
}

/// Làm mượt hướng la bàn bằng trung bình tròn (lọc thông thấp trên vectơ đơn
/// vị) nên không "nhảy" khi qua 0°/360°.
class PtHeadingSmoother {
  PtHeadingSmoother({this.alpha = 0.3});

  /// Trọng số mẫu mới, 0–1. Càng nhỏ càng mượt nhưng càng trễ.
  final double alpha;

  double? _x;
  double? _y;

  /// Hướng đã làm mượt (0 ≤ độ < 360), `null` nếu chưa có mẫu nào.
  double? get value {
    final x = _x, y = _y;
    if (x == null || y == null) return null;
    return ((math.atan2(y, x) * 180 / math.pi) % 360 + 360) % 360;
  }

  /// Nạp một mẫu, trả hướng đã làm mượt.
  double add(double deg) {
    final r = deg * math.pi / 180;
    final cx = math.cos(r);
    final cy = math.sin(r);
    final x = _x, y = _y;
    if (x == null || y == null) {
      _x = cx;
      _y = cy;
    } else {
      _x = x + (cx - x) * alpha;
      _y = y + (cy - y) * alpha;
    }
    return value!;
  }

  void reset() {
    _x = null;
    _y = null;
  }
}

/// "Ổn định" = trong cửa sổ [window] gần đây, mọi mẫu lệch khỏi hướng trung
/// bình không quá [tolerance] độ, và đã có đủ mẫu phủ gần hết cửa sổ.
class PtHeadingStability {
  PtHeadingStability({
    this.window = const Duration(seconds: 1),
    this.tolerance = 2,
  });

  final Duration window;
  final double tolerance;

  final List<({Duration at, double deg})> _samples = [];

  /// Nạp mẫu tại thời điểm [at] (đồng hồ đơn điệu), trả đang ổn định hay chưa.
  bool add(double deg, Duration at) {
    _samples.add((at: at, deg: deg));
    while (_samples.isNotEmpty && at - _samples.first.at > window) {
      _samples.removeAt(0);
    }
    final covered = at - _samples.first.at;
    if (_samples.length < 4 || covered < window * 0.8) return false;
    var sx = 0.0;
    var sy = 0.0;
    for (final s in _samples) {
      final r = s.deg * math.pi / 180;
      sx += math.cos(r);
      sy += math.sin(r);
    }
    final mean = math.atan2(sy, sx) * 180 / math.pi;
    for (final s in _samples) {
      if (ptAngleDiff(mean, s.deg).abs() > tolerance) return false;
    }
    return true;
  }

  void reset() => _samples.clear();
}
