import 'package:flutter/foundation.dart';

import '../domain/pt_entitlement.dart';
import '../domain/pt_error.dart';

/// Giá, số dư và lượt combo của người dùng đang đăng nhập.
@immutable
class PtEntitlementState {
  const PtEntitlementState({
    this.entitlement,
    this.loading = false,
    this.error,
    this.purchasing = false,
  });

  /// Null khi là khách, đang tải lần đầu hoặc chưa lấy được.
  final PtEntitlement? entitlement;
  final bool loading;

  /// Lỗi của lần lấy gần nhất; [entitlement] cũ (nếu có) vẫn giữ để hiện tạm.
  final PtException? error;

  /// Đang mua combo (trừ Xu): khóa các thao tác trả phí.
  final bool purchasing;

  PtEntitlementState withPurchasing(bool value) => PtEntitlementState(
    entitlement: entitlement,
    loading: loading,
    error: error,
    purchasing: value,
  );
}
