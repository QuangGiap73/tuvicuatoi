import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/wallet_repository.dart';
import '../state/payment_order_state.dart';

class PaymentOrdersController extends Notifier<PaymentOrdersState> {
  CancelToken? _token;

  @override
  PaymentOrdersState build() {
    ref.watch(authSessionUserIdProvider);
    _token?.cancel('Phiên đăng nhập đã thay đổi');
    ref.onDispose(() => _token?.cancel());
    return const PaymentOrdersState();
  }

  Future<void> load({bool force = false}) async {
    if (state.isLoading || (!force && state.isFresh)) return;
    _token?.cancel();
    final token = CancelToken();
    _token = token;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final orders = await ref
          .read(walletRepositoryProvider)
          .getMyOrders(cancelToken: token);
      if (token.isCancelled) return;
      state = state.copyWith(
        orders: orders,
        isLoading: false,
        fetchedAt: DateTime.now(),
      );
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) return;
      state = state.copyWith(isLoading: false, error: error.message);
    } on WalletException catch (error) {
      state = state.copyWith(isLoading: false, error: error.message);
    }
  }
}
