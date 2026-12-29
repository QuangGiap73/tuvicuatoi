import 'package:flutter/foundation.dart';

/// Một trong 8 quái (Bát Quái). Số thứ tự theo Tiên Thiên Bát Quái, đúng với
/// `upperTrigram` / `lowerTrigram` / `palaceTrigram` của máy chủ.
@immutable
class KdTrigram {
  const KdTrigram(this.id, this.name, this.nature, this.element, this.bits);

  /// 1 Càn · 2 Đoài · 3 Ly · 4 Chấn · 5 Tốn · 6 Khảm · 7 Cấn · 8 Khôn.
  final int id;
  final String name;

  /// Tượng thiên nhiên: Thiên, Trạch, Hỏa, Lôi, Phong, Thủy, Sơn, Địa.
  final String nature;
  final String element;

  /// 3 hào, **hào dưới ở đầu chuỗi** ("1" = dương, "0" = âm).
  final String bits;

  static const all = [
    KdTrigram(1, 'Càn', 'Thiên', 'Kim', '111'),
    KdTrigram(2, 'Đoài', 'Trạch', 'Kim', '110'),
    KdTrigram(3, 'Ly', 'Hỏa', 'Hỏa', '101'),
    KdTrigram(4, 'Chấn', 'Lôi', 'Mộc', '100'),
    KdTrigram(5, 'Tốn', 'Phong', 'Mộc', '011'),
    KdTrigram(6, 'Khảm', 'Thủy', 'Thủy', '010'),
    KdTrigram(7, 'Cấn', 'Sơn', 'Thổ', '001'),
    KdTrigram(8, 'Khôn', 'Địa', 'Thổ', '000'),
  ];

  /// Quái theo số thứ tự (1..8); `null` nếu ngoài khoảng.
  static KdTrigram? byId(int? id) =>
      id != null && id >= 1 && id <= 8 ? all[id - 1] : null;

  /// Quái theo 3 hào (hào dưới trước); `null` nếu chuỗi không hợp lệ.
  static KdTrigram? byBits(String bits) {
    for (final t in all) {
      if (t.bits == bits) return t;
    }
    return null;
  }

  @override
  bool operator ==(Object other) => other is KdTrigram && other.id == id;

  @override
  int get hashCode => id;
}
