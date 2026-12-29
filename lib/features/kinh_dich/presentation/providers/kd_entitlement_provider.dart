import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/kinh_dich_repository.dart';
import '../../domain/kd_entitlement.dart';
import '../../domain/kd_error.dart';
import '../../state/kd_entitlement_state.dart';

/// Giá, số dư và lượt combo của người dùng. Khách chưa đăng nhập không gọi
/// máy chủ. Đổi hoặc đăng xuất tài khoản thì bỏ dữ liệu cũ.
class KdEntitlementController extends Notifier<KdEntitlementState> {
  int _generation = 0;

  @override
  KdEntitlementState build() {
    final userId = ref.watch(authSessionUserIdProvider);
    _generation++;
    if (userId == null) return const KdEntitlementState();
    Future.microtask(() {
      if (ref.mounted) refresh();
    });
    return const KdEntitlementState(loading: true);
  }

  /// Lấy lại từ máy chủ. Lỗi thì giữ số liệu cũ và báo lỗi.
  Future<void> refresh() async {
    if (ref.read(authSessionUserIdProvider) == null) return;
    final generation = ++_generation;
    state = KdEntitlementState(entitlement: state.entitlement, loading: true);
    try {
      final value = await ref.read(kinhDichRepositoryProvider).entitlement();
      if (!ref.mounted || generation != _generation) return;
      state = KdEntitlementState(entitlement: value);
      _syncBalance(value);
    } on KdException catch (e) {
      if (!ref.mounted || generation != _generation) return;
      if (e.kind == KdErrorKind.cancelled) return;
      state = KdEntitlementState(entitlement: state.entitlement, error: e);
    }
  }

  /// Mua combo 5 lượt (**trừ 1.000 Xu thật**). Chỉ một lệnh mỗi lúc. Trả lỗi
  /// (hoặc `null` khi thành công). Mất mạng giữa chừng thì đọc lại quyền lợi
  /// để xem đã mua chưa, và nói rõ cho người dùng chứ không tự thử lại.
  Future<KdException?> purchasePack() async {
    final current = state.entitlement;
    if (state.purchasing ||
        current == null ||
        !current.authenticated ||
        current.coinBalance < current.pack5Cost) {
      return null;
    }
    state = state.copyWith(purchasing: true);
    try {
      final value = await ref.read(kinhDichRepositoryProvider).purchasePack5();
      if (!ref.mounted) return null;
      apply(value);
      return null;
    } on KdException catch (e) {
      if (!ref.mounted) return e;
      state = state.copyWith(purchasing: false);
      final uncertain =
          e.kind == KdErrorKind.timeout ||
          e.kind == KdErrorKind.offline ||
          e.kind == KdErrorKind.unknown;
      if (uncertain) await refresh();
      return e;
    }
  }

  /// Dùng số liệu máy chủ vừa trả kèm một thao tác (luận giải, mua combo).
  void apply(KdEntitlement value) {
    if (!ref.mounted) return;
    _generation++;
    state = KdEntitlementState(entitlement: value);
    _syncBalance(value);
  }

  /// Giữ số dư Xu trên toàn app khớp với máy chủ.
  void _syncBalance(KdEntitlement value) {
    if (!value.authenticated) return;
    ref
        .read(authControllerProvider.notifier)
        .applyCoinBalance(value.coinBalance);
  }
}

final kdEntitlementProvider =
    NotifierProvider<KdEntitlementController, KdEntitlementState>(
      KdEntitlementController.new,
    );
