import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/wallet_repository.dart';
import '../state/top_up_state.dart';

class TopUpController extends Notifier<TopUpState> {
  /// Sau chừng này, mở lại trang giá sẽ âm thầm tải lại danh sách gói.
  static const staleAfter = Duration(minutes: 10);

  CancelToken? _loadToken;
  DateTime? _loadedAt;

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

  /// Mở lại màn hình: chỉ tải lại khi bản đang giữ đã cũ (hoặc chưa có).
  /// Giá và gói đổi hiếm nên không gọi mạng ở mỗi lần mở; lần tải đầu đang
  /// chạy thì bỏ qua.
  Future<void> refreshIfStale() async {
    if (state.isLoading) return;
    final loadedAt = _loadedAt;
    if (loadedAt != null && DateTime.now().difference(loadedAt) < staleAfter) {
      return;
    }
    await load();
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
      _loadedAt = DateTime.now();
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
