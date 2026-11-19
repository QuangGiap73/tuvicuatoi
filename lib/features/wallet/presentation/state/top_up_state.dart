import '../../domain/wallet_models.dart';

enum TopUpTab { coins, membership }

class TopUpState {
  const TopUpState({
    this.coinPackages = const [],
    this.memberships = const [],
    this.paymentSetting = const PaymentSetting(),
    this.selectedTab = TopUpTab.coins,
    this.isLoading = false,
    this.error,
  });

  final List<CoinPackage> coinPackages;
  final List<MembershipPackage> memberships;
  final PaymentSetting paymentSetting;
  final TopUpTab selectedTab;
  final bool isLoading;
  final String? error;

  TopUpState copyWith({
    List<CoinPackage>? coinPackages,
    List<MembershipPackage>? memberships,
    PaymentSetting? paymentSetting,
    TopUpTab? selectedTab,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) => TopUpState(
    coinPackages: coinPackages ?? this.coinPackages,
    memberships: memberships ?? this.memberships,
    paymentSetting: paymentSetting ?? this.paymentSetting,
    selectedTab: selectedTab ?? this.selectedTab,
    isLoading: isLoading ?? this.isLoading,
    error: clearError ? null : error ?? this.error,
  );
}
