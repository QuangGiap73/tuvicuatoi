import '../../domain/wallet_models.dart';

/// Trạng thái ví Xu: thông tin kiếm Xu (số dư, điểm danh, nhiệm vụ), cờ đang
/// tải, lỗi và các thao tác đang chạy (để khoá nút, tránh bấm đúp).
class WalletState {
  const WalletState({
    this.info,
    this.isLoading = false,
    this.error,
    this.activeActions = const {},
  });
  final EarnCoinsInfo? info;
  final bool isLoading;
  final String? error;
  final Set<String> activeActions;

  WalletState copyWith({
    EarnCoinsInfo? info,
    bool? isLoading,
    String? error,
    bool clearError = false,
    Set<String>? activeActions,
  }) => WalletState(
    info: info ?? this.info,
    isLoading: isLoading ?? this.isLoading,
    error: clearError ? null : error ?? this.error,
    activeActions: activeActions ?? this.activeActions,
  );
}
