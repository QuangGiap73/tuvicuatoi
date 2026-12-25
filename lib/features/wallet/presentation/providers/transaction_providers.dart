import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/coin_transaction_view.dart';
import '../transaction_history_controller.dart';

/// Các provider của màn Lịch Sử Giao Dịch Xu. Mỗi khối của trang `select` đúng
/// phần của nó trong [transactionHistoryControllerProvider]: tải thêm một
/// trang chỉ dựng lại danh sách, không đụng tới thẻ số dư hay hàng bộ lọc.

typedef TransactionSummary = ({int? balance, int earned, int spent});

final transactionSummaryProvider = Provider.autoDispose<TransactionSummary>(
  (ref) => ref.watch(
    transactionHistoryControllerProvider.select(
      (s) => (balance: s.balance, earned: s.totalEarned, spent: s.totalSpent),
    ),
  ),
);

final transactionFilterProvider = Provider.autoDispose<TransactionFilter>(
  (ref) =>
      ref.watch(transactionHistoryControllerProvider.select((s) => s.filter)),
);

enum TransactionListStage { loading, failed, empty, data }

typedef TransactionListStatus = ({TransactionListStage stage, String? error});

/// Trạng thái chung của vùng danh sách (đang tải lần đầu / lỗi / rỗng / có dòng).
final transactionListStatusProvider =
    Provider.autoDispose<TransactionListStatus>(
      (ref) => ref.watch(
        transactionHistoryControllerProvider.select((s) {
          if (s.rows.isNotEmpty) {
            return (stage: TransactionListStage.data, error: null);
          }
          if (s.isLoading) {
            return (stage: TransactionListStage.loading, error: null);
          }
          if (s.error != null) {
            return (stage: TransactionListStage.failed, error: s.error);
          }
          return (stage: TransactionListStage.empty, error: null);
        }),
      ),
    );

final transactionRowsProvider = Provider.autoDispose<List<CoinTransactionRow>>(
  (ref) =>
      ref.watch(transactionHistoryControllerProvider.select((s) => s.rows)),
);

typedef TransactionFooterStatus = ({bool loadingMore, String? error});

/// Chân danh sách: vòng chờ khi tải thêm, hoặc lỗi kèm "Thử lại".
final transactionFooterProvider = Provider.autoDispose<TransactionFooterStatus>(
  (ref) => ref.watch(
    transactionHistoryControllerProvider.select(
      (s) => (
        loadingMore: s.isLoadingMore,
        error: s.rows.isEmpty ? null : s.error,
      ),
    ),
  ),
);
