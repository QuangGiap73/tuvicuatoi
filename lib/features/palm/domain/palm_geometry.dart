import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'palm_analysis.dart';

/// Khung ảnh ROI mà máy chủ dùng để tính toạ độ đường chỉ tay.
const palmRoiSize = 512.0;

/// Máy chủ có lúc trả đường Tâm/Định Mệnh đi tới một đầu rồi **quay ngược lại
/// đúng lối cũ**; vẽ nguyên sẽ thành nét kép. Cắt phần quay về, chỉ giữ nửa đi.
///
/// Điểm xa điểm đầu nhất là điểm quay đầu. Chỉ cắt khi phần sau nó nằm sát
/// phần trước (trong [tolerance] pixel); đường cong bình thường được giữ nguyên.
List<PalmPoint> trimRetrace(List<PalmPoint> points, {double tolerance = 14}) {
  if (points.length < 4) return points;
  var turn = 0;
  var farthest = 0.0;
  for (var i = 1; i < points.length; i++) {
    final d = _distance(points.first, points[i]);
    if (d > farthest) {
      farthest = d;
      turn = i;
    }
  }
  final tail = points.length - 1 - turn;
  if (tail < 2) return points;

  var close = 0;
  for (var i = turn + 1; i < points.length; i++) {
    if (_distanceToPath(points[i], points, turn) <= tolerance) close++;
  }
  return close >= tail * 0.8 ? points.sublist(0, turn + 1) : points;
}

double _distance(PalmPoint a, PalmPoint b) =>
    math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));

/// Khoảng cách từ [p] tới đường gấp khúc đi qua các điểm `0..last`.
double _distanceToPath(PalmPoint p, List<PalmPoint> path, int last) {
  var best = double.infinity;
  for (var i = 0; i < last; i++) {
    best = math.min(best, _distanceToSegment(p, path[i], path[i + 1]));
  }
  return best;
}

double _distanceToSegment(PalmPoint p, PalmPoint a, PalmPoint b) {
  final dx = b.x - a.x;
  final dy = b.y - a.y;
  final lengthSquared = dx * dx + dy * dy;
  if (lengthSquared == 0) return _distance(p, a);
  final t = (((p.x - a.x) * dx + (p.y - a.y) * dy) / lengthSquared).clamp(
    0.0,
    1.0,
  );
  return _distance(p, PalmPoint(a.x + t * dx, a.y + t * dy));
}

/// Khoảng cách ngắn nhất từ [p] tới đường gấp khúc [path].
double distanceToPolyline(Offset p, List<Offset> path) {
  if (path.isEmpty) return double.infinity;
  if (path.length == 1) return (p - path.first).distance;
  var best = double.infinity;
  for (var i = 0; i < path.length - 1; i++) {
    final a = path[i];
    final b = path[i + 1];
    final d = b - a;
    final lengthSquared = d.dx * d.dx + d.dy * d.dy;
    final t = lengthSquared == 0
        ? 0.0
        : (((p.dx - a.dx) * d.dx + (p.dy - a.dy) * d.dy) / lengthSquared).clamp(
            0.0,
            1.0,
          );
    best = math.min(best, (p - (a + d * t)).distance);
  }
  return best;
}
