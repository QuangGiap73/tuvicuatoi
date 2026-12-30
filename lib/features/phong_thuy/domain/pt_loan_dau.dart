import 'package:flutter/foundation.dart';

/// 12 lỗi hình thế (Loan Đầu) hay gặp ở nhà ở đô thị: chữ lấy nguyên từ bản web
/// tuvicuatoi.com (phần tiếng Việt), điểm trừ và mức độ lấy từ bộ máy tính của
/// web. Máy chủ `analyze` trả lại cùng mã và điểm trừ cho lỗi đã chọn.
enum PtLoanDauSeverity {
  cao('CAO'),
  trungBinh('TRUNG_BINH');

  const PtLoanDauSeverity(this.api);

  final String api;

  static PtLoanDauSeverity parse(String? api) => api == 'CAO' ? cao : trungBinh;
}

/// Nhóm lọc trong danh sách lỗi (các chip "Cửa & Gió", "Bếp & Nhà vệ sinh",
/// "Ngủ & Bàn").
enum PtLoanDauGroup {
  doorWind('Cửa & Gió'),
  kitchenWc('Bếp & Nhà vệ sinh'),
  bedDesk('Ngủ & Bàn');

  const PtLoanDauGroup(this.label);

  final String label;
}

@immutable
class PtLoanDauItem {
  const PtLoanDauItem({
    required this.code,
    required this.title,
    required this.classical,
    required this.friendly,
    required this.mitigation,
    required this.severity,
    required this.penalty,
    required this.group,
  });

  final String code;
  final String title;

  /// Cách nói cổ học (chế độ Chuyên sâu) và cách nói đời thường (Phổ thông).
  final String classical;
  final String friendly;

  /// Cách xử lý đề nghị.
  final String mitigation;
  final PtLoanDauSeverity severity;

  /// Điểm trừ vào "độ thoáng sáng" khi lỗi được chọn.
  final int penalty;
  final PtLoanDauGroup group;
}

const ptLoanDauItems = <PtLoanDauItem>[
  PtLoanDauItem(
    code: 'LD_XUYEN_TAM',
    title: 'Cửa chính thông thẳng cửa sau / ban công',
    classical: 'Xuyên Đường Sát — khí vào không tụ lại minh đường.',
    friendly:
        'Tạo gió lùa mạnh và giảm cảm giác riêng tư khi tầm nhìn xuyên suốt toàn nhà.',
    mitigation:
        'Đặt bình phong, kệ trang trí thoáng hoặc chậu cây cao lệch nhẹ giữa hai cửa để chắn gió lùa.',
    severity: PtLoanDauSeverity.cao,
    penalty: 15,
    group: PtLoanDauGroup.doorWind,
  ),
  PtLoanDauItem(
    code: 'LD_THIEU_SANG',
    title: 'Thiếu ánh sáng tự nhiên & thông gió đối lưu',
    classical: 'Âm khí tích tụ do thiếu nắng gió tự nhiên.',
    friendly:
        'Thiếu sáng ban ngày dễ gây mệt mỏi, uể oải, đồng thời nhà bí ẩm dễ sinh nấm mốc và ngột ngạt.',
    mitigation:
        'Mở rộng rèm đón nắng, chọn sơn tường màu sáng, dùng đèn ánh sáng ấm dịu tự nhiên và quạt thông gió hoặc hút ẩm.',
    severity: PtLoanDauSeverity.cao,
    penalty: 15,
    group: PtLoanDauGroup.doorWind,
  ),
  PtLoanDauItem(
    code: 'LD_DOI_CUA',
    title: 'Cửa chính đối diện thẳng cửa hàng xóm / cửa phòng ngủ đối nhau',
    classical: 'Môn Xung Sát — hai luồng khí nạp đẩy nhau trực diện.',
    friendly:
        'Giảm cảm giác riêng tư và dễ nghe thấy tiếng đóng mở cửa từ phòng hoặc nhà đối diện.',
    mitigation:
        'Giữ khoảng đệm thảm sảnh gọn gàng, gắn ron chắn khe cửa cách âm và tránh treo vật phản chiếu sang đối diện.',
    severity: PtLoanDauSeverity.trungBinh,
    penalty: 8,
    group: PtLoanDauGroup.doorWind,
  ),
  PtLoanDauItem(
    code: 'LD_CUA_THANG_MAY',
    title: 'Cửa chính mở trực diện sảnh thang máy / cầu thang bộ đổ xuống',
    classical: 'Trực Xung / Thoái Khí — lưu thông đứng gây nhiễu trước cửa.',
    friendly:
        'Người qua lại nhiều và tiếng thang máy dễ làm giảm sự yên tĩnh ngay trước cửa nhà.',
    mitigation:
        'Tạo tiền sảnh đệm bằng vách lam gỗ thoáng tách nhẹ khỏi khu sinh hoạt.',
    severity: PtLoanDauSeverity.cao,
    penalty: 12,
    group: PtLoanDauGroup.doorWind,
  ),
  PtLoanDauItem(
    code: 'LD_XA_NGANG',
    title: 'Xà ngang / dầm lộ thiên ép thẳng trên giường ngủ hoặc bàn làm việc',
    classical: 'Hoành Lương Áp Đỉnh — khối kết cấu nặng đè trực diện.',
    friendly:
        'Tạo cảm giác nặng nề đè phía trên khi nhìn lên trần, khiến giấc ngủ kém sâu và dễ căng thẳng.',
    mitigation:
        'Dịch chuyển giường hoặc bàn lệch khỏi đường chiếu dầm, hoặc đóng trần phẳng nếu đủ chiều cao.',
    severity: PtLoanDauSeverity.cao,
    penalty: 12,
    group: PtLoanDauGroup.bedDesk,
  ),
  PtLoanDauItem(
    code: 'LD_BEP_BON_RUA',
    title: 'Bếp nấu đặt quá sát hoặc đối diện trực tiếp chậu rửa',
    classical: 'Thủy Hỏa Tương Xung ngay trong khu bếp.',
    friendly:
        'Nước bắn dễ gây trơn trượt, mất an toàn cho bếp điện và bất tiện khi nấu nướng.',
    mitigation:
        'Tạo khoảng đệm mặt bàn chuẩn bị ít nhất 60 cm giữa chậu rửa và mặt bếp.',
    severity: PtLoanDauSeverity.trungBinh,
    penalty: 8,
    group: PtLoanDauGroup.kitchenWc,
  ),
  PtLoanDauItem(
    code: 'LD_BEP_WC',
    title:
        'Cửa bếp / bếp nấu hướng thẳng cửa nhà vệ sinh hoặc chung vách đầu giường',
    classical: 'Uế khí xâm phạm khu thực phẩm & phòng nghỉ.',
    friendly:
        'Hơi ẩm và mùi từ nhà vệ sinh dễ lan sang khu bếp, còn tiếng xả nước dễ làm giật mình lúc ngủ.',
    mitigation:
        'Luôn đóng kín cửa nhà vệ sinh, bật quạt hút mùi thường xuyên và tránh kê đầu giường sát tường ống nước.',
    severity: PtLoanDauSeverity.cao,
    penalty: 12,
    group: PtLoanDauGroup.kitchenWc,
  ),
  PtLoanDauItem(
    code: 'LD_WC_TRUNG_TAM',
    title: 'Nhà vệ sinh nằm ngay chính giữa nhà',
    classical: 'Trung Cung Thụ Ô — tâm điểm nhà bị ẩm ướt lan tỏa.',
    friendly: 'Thiếu cửa sổ tự nhiên khiến hơi ẩm và mùi khó thoát ra ngoài.',
    mitigation:
        'Dùng quạt hút công suất cao có van một chiều, giữ bề mặt luôn khô ráo và sáng sạch.',
    severity: PtLoanDauSeverity.cao,
    penalty: 15,
    group: PtLoanDauGroup.kitchenWc,
  ),
  PtLoanDauItem(
    code: 'LD_DAU_GIUONG_HO',
    title: 'Đầu giường không tựa vào tường kín',
    classical: 'Huyền Vũ khuyết — thiếu điểm tựa phía sau.',
    friendly:
        'Thiếu điểm tựa vững chãi phía sau, dễ mệt mỏi do gió lùa hoặc tiếng ồn từ cửa sổ.',
    mitigation:
        'Xoay đầu giường tựa vào tường kín; nếu phía sau có cửa sổ hãy dùng rèm dày hai lớp và thành đầu giường cao vững.',
    severity: PtLoanDauSeverity.cao,
    penalty: 12,
    group: PtLoanDauGroup.bedDesk,
  ),
  PtLoanDauItem(
    code: 'LD_LUNG_GHE_CUA',
    title: 'Bàn làm việc ngồi quay lưng thẳng ra cửa ra vào',
    classical: 'Phản Bối Môn — ngồi quay lưng với lối vào.',
    friendly:
        'Mất tầm bao quát phía sau làm giảm tập trung và dễ giật mình khi có người bước vào.',
    mitigation:
        'Đặt bàn ở vị trí tựa lưng tường đặc, tầm mắt quan sát được cửa vào theo góc chéo.',
    severity: PtLoanDauSeverity.trungBinh,
    penalty: 8,
    group: PtLoanDauGroup.bedDesk,
  ),
  PtLoanDauItem(
    code: 'LD_GUONG_SOI_GIUONG',
    title: 'Gương lớn chiếu thẳng vào giường ngủ hoặc trực diện cửa chính',
    classical: 'Phản Quang Sát — phản xạ hình ảnh đột ngột.',
    friendly:
        'Bóng phản chiếu ban đêm dễ gây giật mình và khó ngủ lại khi thức giấc.',
    mitigation:
        'Đặt gương trong cánh tủ hoặc xoay lệch hẳn hướng chiếu vào giường.',
    severity: PtLoanDauSeverity.trungBinh,
    penalty: 7,
    group: PtLoanDauGroup.bedDesk,
  ),
  PtLoanDauItem(
    code: 'LD_HANH_LANG_DAM',
    title: 'Hành lang dài thẳng tắp đâm trực diện cửa phòng ngủ',
    classical: 'Thương Sát — khí dẫn thẳng vào không gian tĩnh.',
    friendly:
        'Gió lùa và tiếng bước chân dọc hành lang đi thẳng vào phòng ngủ gây ồn.',
    mitigation:
        'Trải thảm giảm tiếng ồn, bố trí đèn hắt nhịp nhàng hoặc treo tranh dọc vách làm mềm lối đi.',
    severity: PtLoanDauSeverity.trungBinh,
    penalty: 8,
    group: PtLoanDauGroup.bedDesk,
  ),
];

/// Tra lỗi theo mã; null nếu mã lạ.
PtLoanDauItem? ptLoanDauByCode(String code) {
  for (final i in ptLoanDauItems) {
    if (i.code == code) return i;
  }
  return null;
}

/// Các mã đã chọn theo đúng thứ tự danh sách (để gửi lên máy chủ ổn định).
List<String> ptLoanDauOrdered(Set<String> codes) => [
  for (final item in ptLoanDauItems)
    if (codes.contains(item.code)) item.code,
];

/// "Độ thoáng sáng" 0–100 của ngôi nhà theo các lỗi đã chọn: 100 trừ điểm của
/// từng lỗi, thấp nhất 20 (như web). Mã lạ bị bỏ qua.
int ptLoanDauScore(Iterable<String> codes) {
  var penalty = 0;
  for (final code in codes.toSet()) {
    penalty += ptLoanDauByCode(code)?.penalty ?? 0;
  }
  final score = 100 - penalty;
  return score < 20 ? 20 : score;
}
