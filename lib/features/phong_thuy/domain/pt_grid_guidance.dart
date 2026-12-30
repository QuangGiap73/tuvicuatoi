import 'package:flutter/foundation.dart';

import 'pt_huyen_khong.dart';

/// Nhãn của một góc nhà trên bản đồ 9 góc.
enum PtGridTone {
  /// Có sao Sát (Ngũ Hoàng): nên giữ yên tĩnh.
  quiet('Nên giữ yên tĩnh', 'Nên giữ yên tĩnh'),

  /// Sơn hoặc Hướng tinh đang đương vận.
  best('Góc tốt nhất', 'Góc tốt nhất'),

  /// Sơn hoặc Hướng tinh của vận kế tiếp.
  good('Góc tốt', 'Góc tốt'),

  /// Có cặp sao 1 và 4: hợp học tập, làm việc.
  study('Hợp học & làm việc', 'Hợp học & làm'),
  normal('Bình thường', 'Bình thường');

  const PtGridTone(this.badge, this.compactBadge);

  /// Chữ đầy đủ và chữ rút gọn cho ô nhỏ.
  final String badge;
  final String compactBadge;
}

/// Gợi ý cho một ô trên bản đồ 9 góc: nhãn + lời khuyên "nên bố trí".
@immutable
class PtGridGuidance {
  const PtGridGuidance(this.tone, this.advice);

  final PtGridTone tone;
  final String advice;

  String get badge => tone.badge;
  String get compactBadge => tone.compactBadge;
  bool get isBest => tone == PtGridTone.best;
}

const _advice = <PtGridTone, String>{
  PtGridTone.quiet:
      'Giữ góc này gọn gàng, sạch thoáng và yên tĩnh; hạn chế khoan đục sửa lớn hay bật đèn đỏ quá gắt. Điểm thêm vật liệu kim loại sáng hoặc màu trắng để không gian dịu hơn.',
  PtGridTone.best:
      'Khu vực đón ánh sáng và nguồn sinh lực mạnh nhất của ngôi nhà. Rất hợp làm phòng khách, nơi sum họp gia đình hoặc góc sinh hoạt chính.',
  PtGridTone.good:
      'Không gian dễ chịu, hài hòa; rất thuận lợi cho nghỉ ngơi, học tập, làm việc tập trung hoặc tiếp khách.',
  PtGridTone.study:
      'Rất hợp đặt bàn học, bàn đọc sách hoặc góc làm việc — giữ mặt bàn gọn gàng và ánh sáng dịu mắt.',
  PtGridTone.normal:
      'Khu vực ổn định, chỉ cần giữ gọn thoáng, đủ ánh sáng tự nhiên và thêm chút sắc xanh cây lá vừa phải.',
};

/// Nhãn của một cung theo sao Sơn / Hướng / Lưu niên và Vận của nhà (công thức
/// của bản web):
/// 1. Có Ngũ Hoàng (số 5) ở Sơn, Hướng hoặc Lưu niên → yên tĩnh.
/// 2. Sơn hoặc Hướng tinh trùng số Vận → tốt nhất.
/// 3. Trùng số Vận kế tiếp (`van % 9 + 1`) → tốt.
/// 4. Có cả sao 1 và sao 4 → hợp học & làm việc.
/// 5. Còn lại → bình thường.
PtGridGuidance ptGridGuidance(PtPalaceStars palace, int van) {
  final stars = palace.activeStars;
  final next = van % 9 + 1;
  final shan = palace.shanStar;
  final xiang = palace.xiangStar;
  final PtGridTone tone;
  if (palace.annualStar == 5 || shan == 5 || xiang == 5) {
    tone = PtGridTone.quiet;
  } else if (shan == van || xiang == van) {
    tone = PtGridTone.best;
  } else if (shan == next || xiang == next) {
    tone = PtGridTone.good;
  } else if (stars.contains(4) && stars.contains(1)) {
    tone = PtGridTone.study;
  } else {
    tone = PtGridTone.normal;
  }
  return PtGridGuidance(tone, _advice[tone]!);
}
