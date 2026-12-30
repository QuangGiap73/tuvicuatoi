import 'pt_stars.dart';

/// Chữ của phần Bản Đồ 9 Góc, chép nguyên từ bản web (namespace `phongthuy`).

/// Tên sao dùng ở dòng Lưu niên, vd. "Lục Bạch (Vũ Khúc)".
const ptStarLongNames = <int, String>{
  1: 'Nhất Bạch (Tham Lang)',
  2: 'Nhị Hắc (Cự Môn)',
  3: 'Tam Bích (Lộc Tồn)',
  4: 'Tứ Lục (Văn Khúc)',
  5: 'Ngũ Hoàng (Liêm Trinh)',
  6: 'Lục Bạch (Vũ Khúc)',
  7: 'Thất Xích (Phá Quân)',
  8: 'Bát Bạch (Tả Phụ)',
  9: 'Cửu Tử (Hữu Bật)',
};

/// Hành của sao số [n]; rỗng nếu ngoài 1–9.
String ptStarElement(int n) => ptStars[n]?.element ?? '';

/// "Tây tứ mệnh" → "Tây Tứ Mệnh" (máy chủ trả chữ thường).
String ptGroupLabel(String group) {
  if (group.isEmpty) return '';
  return group
      .split(' ')
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
      .join(' ');
}

const ptMapQuickTitle = 'Gợi Ý Sắp Xếp Nhanh Cho Nhà Bạn';
const ptMapAdviceTitle = 'Khuyến Nghị Phối Hợp Không Gian';

const ptAgeGoodDesc =
    'Hướng này hợp tuổi bạn — rất nên ưu tiên kê đầu giường, đặt bàn làm việc hoặc sinh hoạt thường xuyên.';

/// [goodDirections] là danh sách 4 hướng hợp tuổi (rỗng thì bỏ ngoặc).
String ptAgeOtherDesc(List<String> goodDirections) {
  final dirs = goodDirections.isEmpty ? '' : ' (${goodDirections.join(', ')})';
  return 'Không thuộc 4 hướng hợp tuổi bạn$dirs — vẫn sinh hoạt bình thường, chỉ cần giữ gọn thoáng và tránh kê đầu giường quay thẳng hướng này.';
}
