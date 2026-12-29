import 'package:flutter/foundation.dart';

/// Phương pháp lập quẻ (giá trị đúng như máy chủ).
enum KdMethod {
  threeCoins('three_coins', '3 Đồng Xu'),
  yarrowStalks('yarrow_stalks', 'Cỏ Thi'),
  maiHoaTime('mai_hoa_time', 'Mai Hoa theo giờ'),
  maiHoaNumbers('mai_hoa_numbers', 'Mai Hoa theo số');

  const KdMethod(this.api, this.label);

  final String api;
  final String label;

  bool get isMaiHoa => this == maiHoaTime || this == maiHoaNumbers;

  static KdMethod? tryParse(String? api) {
    for (final m in values) {
      if (m.api == api) return m;
    }
    return null;
  }
}

/// Tham số lập quẻ; dùng cho cả `cast` lẫn `interpret` (máy chủ tính lại bảng
/// quẻ từ chính các tham số này, nên phải gửi đúng những gì đã dùng để gieo).
@immutable
class KdCastRequest {
  const KdCastRequest.threeCoins(List<int> this.lines, {this.timestamp})
    : method = KdMethod.threeCoins,
      mode = null,
      firstNumber = null,
      secondNumber = null,
      thirdNumber = null;

  const KdCastRequest.yarrow(List<int> this.lines, {this.mode, this.timestamp})
    : method = KdMethod.yarrowStalks,
      firstNumber = null,
      secondNumber = null,
      thirdNumber = null;

  const KdCastRequest.maiHoaTime({this.timestamp})
    : method = KdMethod.maiHoaTime,
      lines = null,
      mode = null,
      firstNumber = null,
      secondNumber = null,
      thirdNumber = null;

  const KdCastRequest.maiHoaNumbers(
    int this.firstNumber,
    int this.secondNumber, {
    this.thirdNumber,
    this.timestamp,
  }) : method = KdMethod.maiHoaNumbers,
       lines = null,
       mode = null;

  final KdMethod method;

  /// 6 hào từ hào 1 đến hào 6, mỗi hào thuộc {6, 7, 8, 9}.
  final List<int>? lines;

  /// Chỉ cỏ thi: `18_steps` (mặc định) hoặc `classical`.
  final String? mode;
  final int? firstNumber;
  final int? secondNumber;
  final int? thirdNumber;

  /// Thời điểm gieo; bỏ trống thì máy chủ lấy giờ hiện tại.
  final DateTime? timestamp;

  /// Có đủ tham số để máy chủ nhận không (kiểm tra sơ bộ phía máy).
  bool get isComplete => switch (method) {
    KdMethod.threeCoins ||
    KdMethod.yarrowStalks => lines == null || _validLines(lines!),
    KdMethod.maiHoaTime => true,
    KdMethod.maiHoaNumbers =>
      (firstNumber ?? 0) >= 1 &&
          (secondNumber ?? 0) >= 1 &&
          (thirdNumber == null || thirdNumber! >= 1),
  };

  static bool _validLines(List<int> v) =>
      v.length == 6 && v.every((e) => e >= 6 && e <= 9);

  Map<String, Object> toJson() => {
    'method': method.api,
    if (timestamp != null) 'timestamp': isoWithOffset(timestamp!),
    'lines': ?lines,
    'mode': ?mode,
    'firstNumber': ?firstNumber,
    'secondNumber': ?secondNumber,
    'thirdNumber': ?thirdNumber,
  };
}

/// ISO-8601 kèm múi giờ ("2026-03-01T09:30:00+07:00"). `toIso8601String` của
/// giờ địa phương không có múi giờ nên máy chủ có thể hiểu lệch giờ.
String isoWithOffset(DateTime time) {
  if (time.isUtc) return time.toIso8601String();
  String two(int n) => n.toString().padLeft(2, '0');
  final offset = time.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final abs = offset.abs();
  final base = time.toIso8601String().split('.').first;
  return '$base$sign${two(abs.inHours)}:${two(abs.inMinutes.remainder(60))}';
}
