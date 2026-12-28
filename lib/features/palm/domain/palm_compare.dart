import 'package:flutter/foundation.dart';

import 'palm_analysis.dart';
import 'palm_enums.dart';
import 'palm_result.dart';
import 'palm_scan.dart';

/// Chọn lần quét tay còn lại để so sánh với lần quét hiện tại: cùng giới tính,
/// tay đối diện, đã có luận giải (nên dựng được kết quả), mới nhất trước.
/// Lịch sử không ghi "của ai" nên đây là phép đoán hợp lý nhất; màn so sánh
/// luôn ghi rõ ngày quét để người dùng tự kiểm tra.
PalmScanSummary? pickOtherHandScan(
  List<PalmScanSummary> history, {
  required String currentScanId,
  required PalmHand? hand,
  required PalmGender? gender,
}) {
  if (hand == null) return null;
  final candidates = history.where(
    (s) =>
        s.scanId != currentScanId &&
        s.hand == hand.opposite &&
        s.hasReading &&
        (gender == null || s.gender == null || s.gender == gender),
  );
  PalmScanSummary? best;
  for (final s in candidates) {
    if (best == null) {
      best = s;
      continue;
    }
    final a = s.createdAt, b = best.createdAt;
    // Có ngày thì lấy mới hơn; thiếu ngày thì giữ thứ tự máy chủ (mới trước).
    if (a != null && b != null && a.isAfter(b)) best = s;
  }
  return best;
}

/// Hai bàn tay đã xếp sẵn: tay trái bên trái, tay phải bên phải.
@immutable
class PalmHandPair {
  const PalmHandPair({required this.left, required this.right});

  /// Xếp [current] và [other] theo tay thật của từng lần quét. Trả `null` khi
  /// hai lần quét cùng một tay (không so sánh được).
  static PalmHandPair? of(PalmResultData current, PalmResultData other) {
    if (current.hand == null || other.hand == null) return null;
    if (current.hand == other.hand) return null;
    return current.hand == PalmHand.left
        ? PalmHandPair(left: current, right: other)
        : PalmHandPair(left: other, right: current);
  }

  final PalmResultData left;
  final PalmResultData right;

  /// Mỗi đường một hàng: tên, màu và đặc điểm của từng tay.
  List<PalmCompareRow> get rows => [
    for (final code in const [
      PalmLineCode.life,
      PalmLineCode.head,
      PalmLineCode.heart,
      PalmLineCode.fate,
    ])
      if (_line(left, code) case final l?)
        PalmCompareRow(
          code: code,
          name: l.name,
          left: l.descriptor,
          right: _line(right, code)?.descriptor ?? '',
        )
      else if (_line(right, code) case final r?)
        PalmCompareRow(code: code, name: r.name, left: '', right: r.descriptor),
  ];

  static PalmDrawLine? _line(PalmResultData data, PalmLineCode code) {
    for (final line in data.drawLines) {
      if (line.code == code) return line;
    }
    return null;
  }
}

@immutable
class PalmCompareRow {
  const PalmCompareRow({
    required this.code,
    required this.name,
    required this.left,
    required this.right,
  });

  final PalmLineCode code;
  final String name;
  final String left;
  final String right;

  /// Hai tay giống nhau về đặc điểm đường này.
  bool get same => left.isNotEmpty && left == right;
}
