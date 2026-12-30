/// Trạng thái của một sao Sơn / Hướng trong một cung (Huyền Không).
enum PtStarStatus {
  vuongKhi('VUONG_KHI', 'Đương vượng'),
  sinhKhi('SINH_KHI', 'Sinh khí'),
  tienKhi('TIEN_KHI', 'Tiến khí'),
  thoaiKhi('THOAI_KHI', 'Thoái khí'),
  nguHoangSat('NGU_HOANG_SAT', 'Sát (5)'),
  suyKhi('SUY_KHI', 'Suy khí'),
  tuSatKhi('TU_SAT_KHI', 'Tử/Sát'),
  unknown('', '');

  const PtStarStatus(this.api, this.label);

  final String api;

  /// Chữ hiển thị (theo bản web).
  final String label;

  static PtStarStatus parse(String? api) {
    for (final s in values) {
      if (s.api == api && s != unknown) return s;
    }
    return unknown;
  }
}

/// Chín sao Cửu Tinh (Lạc Thư) — tên, hành và tên ngắn theo bản web.
class PtStar {
  const PtStar(this.number, this.name, this.element, this.shortName);

  final int number;

  /// Tên đầy đủ kèm sao Bắc Đẩu, vd. "Nhất Bạch Tham Lang".
  final String name;
  final String element;

  /// Tên ngắn, vd. "1 Nhất Bạch".
  final String shortName;
}

const ptStars = <int, PtStar>{
  1: PtStar(1, 'Nhất Bạch Tham Lang', 'Thủy', '1 Nhất Bạch'),
  2: PtStar(2, 'Nhị Hắc Cự Môn', 'Thổ', '2 Nhị Hắc'),
  3: PtStar(3, 'Tam Bích Lộc Tồn', 'Mộc', '3 Tam Bích'),
  4: PtStar(4, 'Tứ Lục Văn Khúc', 'Mộc', '4 Tứ Lục'),
  5: PtStar(5, 'Ngũ Hoàng Liêm Trinh', 'Thổ', '5 Ngũ Hoàng'),
  6: PtStar(6, 'Lục Bạch Vũ Khúc', 'Kim', '6 Lục Bạch'),
  7: PtStar(7, 'Thất Xích Phá Quân', 'Kim', '7 Thất Xích'),
  8: PtStar(8, 'Bát Bạch Tả Phù', 'Thổ', '8 Bát Bạch'),
  9: PtStar(9, 'Cửu Tử Hữu Bật', 'Hỏa', '9 Cửu Tử'),
};

/// Tên ngắn của sao số [n]; rỗng nếu ngoài 1–9.
String ptStarShortName(int n) => ptStars[n]?.shortName ?? '';

/// Độ ở tâm của 8 cung ngoài (Khảm = 0°, theo chiều kim đồng hồ).
const ptPalaceCenterDeg = <String, int>{
  'Khảm': 0,
  'Cấn': 45,
  'Chấn': 90,
  'Tốn': 135,
  'Ly': 180,
  'Khôn': 225,
  'Đoài': 270,
  'Càn': 315,
};

/// Thứ tự 9 ô lưới theo hướng nhìn: Bắc ở trên (kiến trúc) hoặc Nam ở trên
/// (cổ học, Lạc Thư). Đọc từ trái sang phải, trên xuống dưới.
const ptGridNorthTop = [
  'Càn', 'Khảm', 'Cấn', //
  'Đoài', 'Trung', 'Chấn',
  'Khôn', 'Ly', 'Tốn',
];
const ptGridSouthTop = [
  'Tốn', 'Ly', 'Khôn', //
  'Chấn', 'Trung', 'Đoài',
  'Cấn', 'Khảm', 'Càn',
];
