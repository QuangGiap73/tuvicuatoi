import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/phong_thuy_repository.dart';
import '../../domain/pt_entitlement.dart';
import '../../domain/pt_error.dart';
import '../../state/pt_entitlement_state.dart';

/// Lỗi mà máy chủ có thể đã kịp trừ Xu / lượt trước khi app nhận được trả lời.
bool ptMayHaveCharged(PtException e) =>
    !e.refunded &&
    switch (e.kind) {
      PtErrorKind.timeout ||
      PtErrorKind.offline ||
      PtErrorKind.server ||
      PtErrorKind.unknown => true,
      _ => false,
    };

/// Biểu phí, số dư và lượt combo. Khách cũng đọc được biểu phí; đổi hoặc đăng
/// xuất tài khoản thì bỏ dữ liệu cũ.
class PtEntitlementController extends Notifier<PtEntitlementState> {
  int _generation = 0;

  @override
  PtEntitlementState build() {
    // Dựng lại khi đổi tài khoản để không giữ số dư của người trước.
    ref.watch(authSessionUserIdProvider);
    _generation++;
    Future.microtask(() {
      if (ref.mounted) refresh();
    });
    return const PtEntitlementState(loading: true);
  }

  /// Lấy lại từ máy chủ. Lỗi thì giữ số liệu cũ và báo lỗi.
  Future<void> refresh() async {
    final generation = ++_generation;
    state = PtEntitlementState(
      entitlement: state.entitlement,
      loading: true,
      purchasing: state.purchasing,
    );
    try {
      final value = await ref.read(phongThuyRepositoryProvider).entitlement();
      if (!ref.mounted || generation != _generation) return;
      state = PtEntitlementState(
        entitlement: value,
        purchasing: state.purchasing,
      );
      _syncBalance(value);
    } on PtException catch (e) {
      if (!ref.mounted || generation != _generation) return;
      state = PtEntitlementState(
        entitlement: state.entitlement,
        error: e,
        purchasing: state.purchasing,
      );
    }
  }

  /// Mua combo 5 lượt (**trừ Xu thật**). Chỉ một lệnh mỗi lúc và chỉ khi đủ Xu.
  /// Trả lỗi (hoặc null khi thành công); không chắc đã trừ chưa thì đọc lại số
  /// dư chứ không tự thử lại.
  Future<PtException?> purchasePack() async {
    final current = state.entitlement;
    if (state.purchasing ||
        current == null ||
        !current.authenticated ||
        current.coinBalance < current.pack5Cost) {
      return null;
    }
    final userId = ref.read(authSessionUserIdProvider);
    state = state.withPurchasing(true);
    try {
      final value = await ref.read(phongThuyRepositoryProvider).purchasePack5();
      if (!ref.mounted || ref.read(authSessionUserIdProvider) != userId) {
        return null;
      }
      settle(value, shown: true);
      return null;
    } on PtException catch (e) {
      if (!ref.mounted || ref.read(authSessionUserIdProvider) != userId) {
        return e;
      }
      state = state.withPurchasing(false);
      if (ptMayHaveCharged(e) || e.kind == PtErrorKind.insufficientCoins) {
        await refresh();
      }
      return e;
    }
  }

  /// Sau một thao tác trả phí: ghi ngay số dư máy chủ vừa báo rồi đọc lại đủ
  /// quyền lợi (phản hồi kèm theo thiếu vài trường như lượt Hội viên còn lại).
  /// [shown] thì hiện luôn số liệu đó trong lúc chờ.
  void settle(PtEntitlement? value, {bool shown = false}) {
    if (!ref.mounted) return;
    if (value != null && value.authenticated) {
      if (shown) state = PtEntitlementState(entitlement: value);
      _syncBalance(value);
    }
    state = state.withPurchasing(false);
    refresh();
  }

  /// Giữ số dư Xu trên toàn app khớp với máy chủ.
  void _syncBalance(PtEntitlement value) {
    if (!value.authenticated) return;
    ref
        .read(authControllerProvider.notifier)
        .applyCoinBalance(value.coinBalance);
  }
}

final ptEntitlementProvider =
    NotifierProvider<PtEntitlementController, PtEntitlementState>(
      PtEntitlementController.new,
    );
