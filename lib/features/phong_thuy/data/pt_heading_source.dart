import 'package:flutter/foundation.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Một mẫu đọc la bàn điện thoại.
@immutable
class PtHeadingSample {
  const PtHeadingSample({this.heading, this.accuracy});

  /// Hướng đầu máy chỉ tới (0–360, Bắc từ = 0); `null` khi cảm biến chưa có số.
  final double? heading;

  /// Sai số ± độ do hệ điều hành báo (Android chỉ ước lượng thô); `null` nếu
  /// không biết.
  final double? accuracy;
}

/// Nguồn hướng của điện thoại. Tách riêng để test thay bằng bộ giả và để máy
/// không có la bàn vẫn dùng được bằng tay.
abstract class PtHeadingSource {
  /// Luồng mẫu, hoặc `null` nếu máy không có cảm biến la bàn.
  Stream<PtHeadingSample>? watch();
}

/// Đọc từ cảm biến thật qua `flutter_compass` (Android: rotation-vector, dự
/// phòng gia tốc + từ kế; iOS: CLHeading). Giới hạn ~25 mẫu/giây để máy yếu
/// không phải xử lý dồn.
class FlutterCompassHeadingSource implements PtHeadingSource {
  const FlutterCompassHeadingSource();

  static const _minGap = Duration(milliseconds: 40);

  @override
  Stream<PtHeadingSample>? watch() {
    final events = FlutterCompass.events;
    if (events == null) return null;
    final clock = Stopwatch()..start();
    var last = Duration(milliseconds: -1000);
    return events
        .where((_) {
          final now = clock.elapsed;
          if (now - last < _minGap) return false;
          last = now;
          return true;
        })
        .map((e) => PtHeadingSample(heading: e.heading, accuracy: e.accuracy));
  }
}

final ptHeadingSourceProvider = Provider<PtHeadingSource>(
  (ref) => const FlutterCompassHeadingSource(),
);

/// Đồng hồ đơn điệu cho bộ đo ổn định; test ghi đè để điều khiển thời gian.
final ptClockProvider = Provider<Duration Function()>((ref) {
  final watch = Stopwatch()..start();
  return () => watch.elapsed;
});
