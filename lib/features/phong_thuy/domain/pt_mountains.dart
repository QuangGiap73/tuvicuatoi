import 'package:flutter/foundation.dart';

/// 24 Sơn của La Kinh: mỗi Sơn rộng 15°, Tý ở tâm 0° (Bắc), tăng theo chiều kim
/// đồng hồ. Bảng này **lấy từ máy chủ** (`/api/phong-thuy/analyze`, gọi ở tâm
/// từng Sơn, lưu ở `test/fixtures/phong_thuy/mountains_centers.json`) và được
/// kiểm lại bằng test: nếu máy chủ đổi bảng, test đỏ.
@immutable
class PtMountain {
  const PtMountain(
    this.index,
    this.name,
    this.hanzi,
    this.palace,
    this.palaceNumber,
    this.direction,
    this.element,
    this.yuanLong,
    this.sign,
    this.substituteStar,
  );

  final int index;
  final String name;
  final String hanzi;

  /// Cung (quái) chứa Sơn này, vd. "Khảm".
  final String palace;

  /// Số Lạc Thư của cung (1–9).
  final int palaceNumber;

  /// Hướng 8 phương, vd. "Đông Bắc".
  final String direction;

  /// Ngũ hành của Sơn.
  final String element;

  /// Nguyên Long: Thiên / Nhân / Địa.
  final String yuanLong;

  /// Dấu +1 / -1 quyết định sao bay thuận hay nghịch.
  final int sign;
  final int substituteStar;

  /// Độ ở tâm Sơn (0, 15, 30 …).
  double get centerDeg => index * 15.0;

  /// Độ bắt đầu và kết thúc của Sơn (cuộn vòng 0–360).
  double get startDeg => (centerDeg - 7.5 + 360) % 360;
  double get endDeg => (centerDeg + 7.5) % 360;
}

/// Bảng 24 Sơn theo thứ tự trên vòng tròn (Tý, Quý, Sửu, Cấn, Dần, Giáp, …).
const ptMountains = <PtMountain>[
  PtMountain(0, 'Tý', '子', 'Khảm', 1, 'Bắc', 'Thủy', 'Thiên', -1, 1),
  PtMountain(1, 'Quý', '癸', 'Khảm', 1, 'Bắc', 'Thủy', 'Nhân', -1, 1),
  PtMountain(2, 'Sửu', '丑', 'Cấn', 8, 'Đông Bắc', 'Thổ', 'Địa', -1, 7),
  PtMountain(3, 'Cấn', '艮', 'Cấn', 8, 'Đông Bắc', 'Thổ', 'Thiên', 1, 7),
  PtMountain(4, 'Dần', '寅', 'Cấn', 8, 'Đông Bắc', 'Mộc', 'Nhân', 1, 9),
  PtMountain(5, 'Giáp', '甲', 'Chấn', 3, 'Đông', 'Mộc', 'Địa', 1, 1),
  PtMountain(6, 'Mão', '卯', 'Chấn', 3, 'Đông', 'Mộc', 'Thiên', -1, 2),
  PtMountain(7, 'Ất', '乙', 'Chấn', 3, 'Đông', 'Mộc', 'Nhân', -1, 2),
  PtMountain(8, 'Thìn', '辰', 'Tốn', 4, 'Đông Nam', 'Thổ', 'Địa', -1, 6),
  PtMountain(9, 'Tốn', '巽', 'Tốn', 4, 'Đông Nam', 'Mộc', 'Thiên', 1, 6),
  PtMountain(10, 'Tỵ', '巳', 'Tốn', 4, 'Đông Nam', 'Hỏa', 'Nhân', 1, 6),
  PtMountain(11, 'Bính', '丙', 'Ly', 9, 'Nam', 'Hỏa', 'Địa', 1, 7),
  PtMountain(12, 'Ngọ', '午', 'Ly', 9, 'Nam', 'Hỏa', 'Thiên', -1, 9),
  PtMountain(13, 'Đinh', '丁', 'Ly', 9, 'Nam', 'Hỏa', 'Nhân', -1, 9),
  PtMountain(14, 'Mùi', '未', 'Khôn', 2, 'Tây Nam', 'Thổ', 'Địa', -1, 2),
  PtMountain(15, 'Khôn', '坤', 'Khôn', 2, 'Tây Nam', 'Thổ', 'Thiên', 1, 2),
  PtMountain(16, 'Thân', '申', 'Khôn', 2, 'Tây Nam', 'Kim', 'Nhân', 1, 1),
  PtMountain(17, 'Canh', '庚', 'Đoài', 7, 'Tây', 'Kim', 'Địa', 1, 9),
  PtMountain(18, 'Dậu', '酉', 'Đoài', 7, 'Tây', 'Kim', 'Thiên', -1, 7),
  PtMountain(19, 'Tân', '辛', 'Đoài', 7, 'Tây', 'Kim', 'Nhân', -1, 7),
  PtMountain(20, 'Tuất', '戌', 'Càn', 6, 'Tây Bắc', 'Thổ', 'Địa', -1, 6),
  PtMountain(21, 'Càn', '乾', 'Càn', 6, 'Tây Bắc', 'Kim', 'Thiên', 1, 6),
  PtMountain(22, 'Hợi', '亥', 'Càn', 6, 'Tây Bắc', 'Thủy', 'Nhân', 1, 6),
  PtMountain(23, 'Nhâm', '壬', 'Khảm', 1, 'Bắc', 'Thủy', 'Địa', 1, 2),
];

/// Tra Sơn theo tên ("Ngọ"); null nếu không có.
PtMountain? ptMountainByName(String name) {
  final key = name.trim();
  for (final m in ptMountains) {
    if (m.name == key) return m;
  }
  return null;
}
