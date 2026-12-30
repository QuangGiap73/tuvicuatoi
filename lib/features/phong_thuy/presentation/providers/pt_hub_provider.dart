import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/pt_format.dart';
import '../../state/pt_hub_state.dart';
import '../../state/pt_measure_state.dart';
import 'pt_account_scope.dart';

/// Phần đang mở của trang Phong Thủy. Mỗi lần vào trang bắt đầu từ phần được
/// yêu cầu trong đường dẫn; rời trang thì bỏ.
class PtHubPartController extends Notifier<PtHubPart> {
  PtHubPartController(this._initial);

  final PtHubPart _initial;

  @override
  PtHubPart build() => _initial;

  void select(PtHubPart part) {
    if (state != part) state = part;
  }
}

final ptHubPartProvider = NotifierProvider.autoDispose
    .family<PtHubPartController, PtHubPart, PtHubPart>(PtHubPartController.new);

/// Chế độ xem (Phổ thông / Chuyên sâu) và chiều la bàn (Bắc / Nam trên), giữ
/// khi đổi phần; rời trang thì bỏ.
class PtViewSettingsController extends Notifier<PtViewSettings> {
  @override
  PtViewSettings build() => const PtViewSettings();

  void setMode(PtViewMode mode) {
    if (state.mode != mode) state = state.copyWith(mode: mode);
  }

  void setOrientation(PtOrientation orientation) {
    if (state.orientation != orientation) {
      state = state.copyWith(orientation: orientation);
    }
  }
}

final ptViewSettingsProvider =
    NotifierProvider.autoDispose<PtViewSettingsController, PtViewSettings>(
      PtViewSettingsController.new,
    );

/// Hướng nhà đang đo. Làm tròn 0,1° để kéo mượt mà không sinh trạng thái lẻ.
/// Giữ trong phiên app (xem [ptAccountScopeProvider]).
class PtMeasureController extends Notifier<PtMeasureState> {
  @override
  PtMeasureState build() {
    ref.watch(ptAccountScopeProvider);
    return const PtMeasureState();
  }

  void setFacing(double deg) {
    final v = ptRoundDeg(deg);
    if (v != state.facingDeg) state = PtMeasureState(facingDeg: v);
  }
}

final ptMeasureProvider = NotifierProvider<PtMeasureController, PtMeasureState>(
  PtMeasureController.new,
);
