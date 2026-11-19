import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/wallet_repository.dart';
import '../state/top_up_state.dart';

class TopUpController extends Notifier<TopUpState> {
  CancelToken? _loadToken;

  @override
  TopUpState build() {
    ref.onDispose(() {
      _loadToken?.cancel();
    });
    Future.microtask(load);
    return const TopUpState(isLoading: true);
  }

  void selectTab(TopUpTab tab) {
    if (tab == state.selectedTab) return;
    state = state.copyWith(selectedTab: tab);
  }

  Future<void> load() async {
    if (state.isLoading && state.coinPackages.isNotEmpty) return;
    _loadToken?.cancel('Tải lại danh sách gói');
    final token = CancelToken();
    _loadToken = token;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repository = ref.read(walletRepositoryProvider);
      final catalogFuture = repository.getPackageCatalog(cancelToken: token);
      final membershipFuture = repository.getMembershipPackages(
        cancelToken: token,
      );
      final catalog = await catalogFuture;
      final memberships = await membershipFuture;
      if (token.isCancelled) return;
      state = state.copyWith(
        coinPackages: catalog.packages,
        memberships: memberships,
        paymentSetting: catalog.paymentSetting,
        isLoading: false,
        clearError: true,
      );
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) return;
      state = state.copyWith(isLoading: false, error: error.message);
    } on WalletException catch (error) {
      state = state.copyWith(isLoading: false, error: error.message);
    }
  }
}
