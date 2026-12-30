import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/pt_format.dart';
import '../../domain/pt_room_meta.dart';
import '../../state/pt_rooms_state.dart';
import 'pt_account_scope.dart';
import 'pt_hub_provider.dart';

/// Số đo từng phòng, giữ trong phiên app (xem [ptAccountScopeProvider]).
class PtRoomsController extends Notifier<PtRoomsState> {
  @override
  PtRoomsState build() {
    ref.watch(ptAccountScopeProvider);
    return const PtRoomsState();
  }

  /// Đổi phòng: bỏ góc đang chỉnh dở của phòng trước.
  void select(PtRoomType room) {
    if (room == state.selected) return;
    state = PtRoomsState(selected: room, locked: state.locked);
  }

  /// Chỉnh góc đang xem (chưa lưu).
  void setDegree(double deg) {
    final v = ptRoundDeg(deg);
    if (v == state.draft) return;
    state = PtRoomsState(
      selected: state.selected,
      draft: v,
      locked: state.locked,
    );
  }

  /// Lưu góc đang xem cho phòng đang chọn.
  void lock() {
    final degree = state.ownDegree ?? ref.read(ptMeasureProvider).facingDeg;
    state = PtRoomsState(
      selected: state.selected,
      locked: {...state.locked, state.selected: degree},
    );
  }

  /// Xóa số đã chốt của phòng đang chọn; la bàn vẫn giữ góc đang xem.
  void clear() {
    final degree = state.ownDegree;
    state = PtRoomsState(
      selected: state.selected,
      draft: degree,
      locked: {...state.locked}..remove(state.selected),
    );
  }
}

final ptRoomsProvider = NotifierProvider<PtRoomsController, PtRoomsState>(
  PtRoomsController.new,
);

/// Góc đang xem của phòng đang chọn (chưa có gì thì theo hướng nhà).
final ptRoomDegreeProvider = Provider<double>((ref) {
  final own = ref.watch(ptRoomsProvider.select((s) => s.ownDegree));
  return own ?? ref.watch(ptMeasureProvider.select((s) => s.facingDeg));
});
