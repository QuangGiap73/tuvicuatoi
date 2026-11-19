import '../../domain/wallet_models.dart';

class PaymentOrdersState {
  const PaymentOrdersState({
    this.orders = const [],
    this.isLoading = false,
    this.error,
    this.fetchedAt,
  });

  final List<PaymentOrder> orders;
  final bool isLoading;
  final String? error;
  final DateTime? fetchedAt;

  bool get isFresh =>
      fetchedAt != null && DateTime.now().difference(fetchedAt!).inSeconds < 30;

  PaymentOrdersState copyWith({
    List<PaymentOrder>? orders,
    bool? isLoading,
    String? error,
    DateTime? fetchedAt,
    bool clearError = false,
  }) => PaymentOrdersState(
    orders: orders ?? this.orders,
    isLoading: isLoading ?? this.isLoading,
    error: clearError ? null : error ?? this.error,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
}
