import 'package:flutter/foundation.dart';

import '../domain/kd_entitlement.dart';
import '../domain/kd_error.dart';

/// Quyền lợi luận giải của người dùng hiện tại (giá, số dư, lượt combo).
@immutable
class KdEntitlementState {
  const KdEntitlementState({
    this.entitlement,
    this.loading = false,
    this.error,
    this.purchasing = false,
  });

  final KdEntitlement? entitlement;
  final bool loading;

  /// Lỗi của lần lấy gần nhất; vẫn giữ [entitlement] cũ (nếu có) để hiện tạm.
  final KdException? error;

  /// Đang mua combo 5 lượt (trừ Xu): khóa mọi thao tác mua / luận giải.
  final bool purchasing;

  KdEntitlementState copyWith({bool? purchasing, bool? loading}) =>
      KdEntitlementState(
        entitlement: entitlement,
        loading: loading ?? this.loading,
        error: error,
        purchasing: purchasing ?? this.purchasing,
      );

  bool get hasData => entitlement != null;
}
