import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/kd_hub_state.dart';

/// Tab đang mở của trang Kinh Dịch. Mỗi lần vào trang bắt đầu từ tab được yêu
/// cầu trong đường dẫn; rời trang thì bỏ.
class KdHubTabController extends Notifier<KdHubTab> {
  KdHubTabController(this._initial);

  final KdHubTab _initial;

  @override
  KdHubTab build() => _initial;

  void select(KdHubTab tab) {
    if (state != tab) state = tab;
  }
}

final kdHubTabProvider = NotifierProvider.autoDispose
    .family<KdHubTabController, KdHubTab, KdHubTab>(KdHubTabController.new);
