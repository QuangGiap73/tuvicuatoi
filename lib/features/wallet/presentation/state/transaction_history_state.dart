import 'package:flutter/foundation.dart';

import '../../domain/coin_transaction_view.dart';

/// Bộ lọc của SH-03. "Nạp Xu" chỉ gồm nạp thật (`TOPUP`); quà tặng, điểm danh,
/// thưởng chỉ hiện ở "Tất cả".
enum TransactionFilter {
  all('ALL', 'Tất cả'),
  topup('TOPUP', 'Nạp Xu'),
  spend('MINUS', 'Chi tiêu Xu');

  const TransactionFilter(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

@immutable
class TransactionHistoryState {
  const TransactionHistoryState({
    this.rows = const [],
    this.filter = TransactionFilter.all,
    this.total = 0,
    this.balance,
    this.totalEarned = 0,
    this.totalSpent = 0,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  /// Các dòng đã chuẩn bị sẵn để vẽ (xem [CoinTransactionRow]).
  final List<CoinTransactionRow> rows;
  final TransactionFilter filter;
  final int total;
  final int? balance;
  final int totalEarned;
  final int totalSpent;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  TransactionHistoryState copyWith({
    List<CoinTransactionRow>? rows,
    TransactionFilter? filter,
    int? total,
    int? balance,
    int? totalEarned,
    int? totalSpent,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
  }) => TransactionHistoryState(
    rows: rows ?? this.rows,
    filter: filter ?? this.filter,
    total: total ?? this.total,
    balance: balance ?? this.balance,
    totalEarned: totalEarned ?? this.totalEarned,
    totalSpent: totalSpent ?? this.totalSpent,
    hasMore: hasMore ?? this.hasMore,
    isLoading: isLoading ?? this.isLoading,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    error: clearError ? null : error ?? this.error,
  );
}
