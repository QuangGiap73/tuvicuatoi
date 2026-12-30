import 'package:flutter/foundation.dart';

import '../domain/pt_request.dart';
import '../domain/pt_room_meta.dart';

/// Phần "Đo từng phòng": phòng đang chọn, góc đang chỉnh dở và số đo đã chốt
/// của từng phòng. Tách khỏi hướng nhà: đo phòng không làm đổi hướng nhà.
@immutable
class PtRoomsState {
  const PtRoomsState({
    this.selected = PtRoomType.livingRoom,
    this.draft,
    this.locked = const {},
  });

  final PtRoomType selected;

  /// Góc đang chỉnh cho phòng đang chọn; null thì hiện số đã chốt, chưa chốt
  /// thì hiện theo hướng nhà.
  final double? draft;

  /// Số độ đã chốt (0 ≤ độ < 360) theo phòng.
  final Map<PtRoomType, double> locked;

  /// Góc đang xem của phòng đang chọn; null = chưa chỉnh, chưa chốt.
  double? get ownDegree => draft ?? locked[selected];

  double? get lockedDegree => locked[selected];

  /// Số đo đã chốt theo thứ tự phòng, để gửi kèm khi xin tư vấn.
  List<PtRoomMeasurement> get measurements => measurementsOf(locked);

  static List<PtRoomMeasurement> measurementsOf(
    Map<PtRoomType, double> locked,
  ) => [
    for (final room in PtRoomType.values)
      if (locked[room] case final degree?)
        PtRoomMeasurement(roomType: room, degree: degree),
  ];

  @override
  bool operator ==(Object other) =>
      other is PtRoomsState &&
      other.selected == selected &&
      other.draft == draft &&
      mapEquals(other.locked, locked);

  @override
  int get hashCode => Object.hash(
    selected,
    draft,
    Object.hashAll([for (final room in PtRoomType.values) locked[room]]),
  );
}
