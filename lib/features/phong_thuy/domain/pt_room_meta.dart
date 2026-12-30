import 'package:flutter/foundation.dart';

/// 5 loại phòng API nhận (`measuredRooms[].roomType`).
enum PtRoomType {
  livingRoom('living_room'),
  kitchen('kitchen'),
  bedroom('bedroom'),
  workspace('workspace'),
  altar('altar');

  const PtRoomType(this.api);

  final String api;

  static PtRoomType? parse(String? api) {
    for (final t in values) {
      if (t.api == api) return t;
    }
    return null;
  }

  PtRoomMeta get meta => ptRoomMeta[this]!;
}

/// Chữ hướng dẫn đo và mẹo bài trí cho từng phòng (nguyên văn từ bản web).
@immutable
class PtRoomMeta {
  const PtRoomMeta({
    required this.name,
    required this.shortName,
    required this.holdInstruction,
    required this.directionMeaning,
    required this.goodTips,
    required this.adjustTips,
    this.rotateTip,
    this.magneticNote = false,
  });

  final String name;
  final String shortName;

  /// Cách cầm điện thoại khi đo phòng này.
  final String holdInstruction;

  /// Hướng được đo mang nghĩa gì ở phòng này (đón sáng, đầu giường …).
  final String directionMeaning;

  /// Mẹo khi phòng đã tốt / khi nên chỉnh.
  final List<String> goodTips;
  final List<String> adjustTips;

  /// Mẫu câu gợi ý xoay, có chỗ `{rotation}`; phòng khách không có.
  final String? rotateTip;

  /// Hiện lời nhắc tránh nhiễu từ (bếp từ, thiết bị điện tử) khi đo.
  final bool magneticNote;
}

/// Lời nhắc chung khi đo gần bếp từ / thiết bị điện tử.
const ptMagneticNote =
    'Giữ điện thoại cách mặt bếp từ / thiết bị điện tử khoảng 50cm để la bàn không bị nhiễu từ.';

/// Mẹo "giữ góc yên tĩnh" khi cung có sao Sát (Ngũ Hoàng).
const ptCalmTip =
    'Giữ góc này sạch gọn, yên tĩnh, hạn chế màu đỏ rực hoặc đèn nhấp nháy; điểm nhẹ vật liệu kim loại sáng hoặc gam trắng ngà để dịu mắt.';

const ptRoomMeta = <PtRoomType, PtRoomMeta>{
  PtRoomType.livingRoom: PtRoomMeta(
    name: 'Phòng khách',
    shortName: 'Phòng khách',
    holdInstruction:
        'Đứng trong phòng khách, chĩa cạnh trên điện thoại thẳng ra cửa chính hoặc ban công đón sáng chính.',
    directionMeaning: 'Hướng đón sáng & sinh khí của phòng khách',
    goodTips: [
      'Mở thoáng rèm cửa ban ngày để đón ánh sáng tự nhiên và luồng gió lưu thông êm ái.',
      'Bố trí sofa tựa lưng tường vững, đặt thêm một chậu cây lá xanh mềm để tăng sinh khí sum họp.',
    ],
    adjustTips: [
      'Đặt tấm thảm trung tính hoặc kệ thấp làm điểm đệm giữa cửa ra vào và bộ ghế ngồi để giảm gió lùa trực diện.',
      'Dùng ánh sáng vàng ấm dịu và giữ lối đi cửa chính luôn gọn gàng, không chất giày dép chắn tầm nhìn.',
    ],
  ),
  PtRoomType.kitchen: PtRoomMeta(
    name: 'Phòng bếp',
    shortName: 'Phòng bếp',
    holdInstruction:
        'Đứng tựa lưng vào bếp (theo hướng mặt trước bếp nhìn ra), chĩa điện thoại thẳng ra trước — không chĩa vào tường bếp.',
    directionMeaning: 'Hướng mặt bếp nhìn ra',
    goodTips: [
      'Giữ khoảng đệm mặt bàn chuẩn bị ít nhất 60 cm giữa bếp nấu và chậu rửa để an toàn và thuận tay.',
      'Bật máy hút mùi đều khi nấu để giữ gian bếp luôn khô thoáng, sạch sẽ và ấm cúng.',
    ],
    adjustTips: [
      'Giữ khoảng cách tối thiểu 60 cm giữa bếp nấu và chậu rửa; nếu sát nhau hãy đặt thớt gỗ hoặc vách kính mờ chắn nước ở giữa.',
      'Tăng ánh sáng trắng ấm tại khu nấu, dùng gam gỗ tự nhiên hoặc trắng sáng và giữ cửa nhà vệ sinh gần bếp luôn đóng kín.',
    ],
    rotateTip:
        'Nếu có thể điều chỉnh bố cục bếp, ưu tiên xoay mặt bếp: {rotation}.',
    magneticNote: true,
  ),
  PtRoomType.bedroom: PtRoomMeta(
    name: 'Phòng ngủ',
    shortName: 'Phòng ngủ',
    holdInstruction:
        'Đứng cạnh giường, chĩa cạnh trên điện thoại thẳng về phía bức tường đầu giường nơi bạn gối đầu ngủ.',
    directionMeaning: 'Hướng đầu giường tựa',
    goodTips: [
      'Đảm bảo đầu giường tựa sát bức tường kín vững chãi, tránh đặt ngay dưới thanh dầm trần lộ thiên.',
      'Chọn đèn ngủ ánh sáng vàng ấm dịu và rèm hai lớp để giữ không gian yên tĩnh, dễ ngủ sâu.',
    ],
    adjustTips: [
      'Nếu khó xoay giường, ưu tiên kê đầu giường sát tường kín vững chắc, bổ sung thành đầu giường cao và rèm dày hai lớp chắn gió lùa.',
      'Tránh gương lớn soi thẳng vào giường, giữ gầm giường gọn sạch và dùng chăn ga gam màu dịu nhẹ.',
    ],
    rotateTip:
        'Nếu diện tích phòng cho phép, hãy thử xoay đầu giường: {rotation}.',
  ),
  PtRoomType.workspace: PtRoomMeta(
    name: 'Bàn làm việc',
    shortName: 'Làm việc',
    holdInstruction:
        'Ngồi vào ghế làm việc hoặc học tập, chĩa cạnh trên điện thoại thẳng về phía trước mặt bạn nhìn ra.',
    directionMeaning: 'Hướng ngồi nhìn ra khi làm việc',
    goodTips: [
      'Kê lưng ghế tựa vào tường kín hoặc kệ sách vững để tăng cảm giác an tâm và tập trung sâu.',
      'Giữ mặt bàn gọn gàng, bổ sung đèn bàn ánh sáng dịu mắt và một chậu cây xanh nhỏ góc trái bàn.',
    ],
    adjustTips: [
      'Xoay ghế sao cho lưng có điểm tựa chắc chắn và tầm mắt nhìn chếch được cửa ra vào thay vì quay lưng thẳng ra cửa.',
      'Bố trí thêm đèn bàn ánh sáng tự nhiên ổn định và giảm bớt đồ đạc rối mắt ngay trước tầm nhìn.',
    ],
    rotateTip:
        'Nếu có thể kê lại bàn, ưu tiên xoay hướng ngồi nhìn ra: {rotation}.',
    magneticNote: true,
  ),
  PtRoomType.altar: PtRoomMeta(
    name: 'Bàn thờ',
    shortName: 'Bàn thờ',
    holdInstruction:
        'Đứng tựa lưng vào bàn thờ, chĩa cạnh trên điện thoại thẳng về phía mặt bàn thờ nhìn ra ngoài.',
    directionMeaning: 'Hướng mặt bàn thờ nhìn ra',
    goodTips: [
      'Giữ khu vực bàn thờ luôn trang nghiêm, sạch thoáng, ánh sáng ấm vừa phải và tránh gió điều hòa thổi trực tiếp.',
      'Đảm bảo phía sau bàn thờ là tường đặc chắc chắn, không áp sát tường nhà vệ sinh hay bếp nấu.',
    ],
    adjustTips: [
      'Nếu không gian cố định khó đổi hướng, hãy dùng vách lam gỗ hoặc bình phong nhẹ tạo khoảng đệm trang nghiêm và chắn gió lùa.',
      'Giữ ánh sáng vàng ấm ổn định, hạn chế đặt đồ sinh hoạt ồn ào ngay sát bên cạnh bàn thờ.',
    ],
    rotateTip:
        'Khi sắp xếp hoặc chỉnh vị trí, ưu tiên hướng mặt bàn thờ nhìn ra: {rotation}.',
  ),
};
