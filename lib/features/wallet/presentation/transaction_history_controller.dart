import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/controllers/auth_controller.dart';
import '../data/wallet_repository.dart';
import '../domain/coin_transaction_view.dart';
import 'state/transaction_history_state.dart';

export 'state/transaction_history_state.dart';

/// Lịch sử giao dịch Xu (SH-03).
///
/// - Tải theo trang [_pageSize] dòng; dòng được đổi sang [CoinTransactionRow]
///   ngay khi dữ liệu về nên lúc cuộn không phải tính gì.
/// - Mỗi bộ lọc giữ bản đã tải trong [_filterCache]: đổi bộ lọc hiện ngay,
///   chỉ tải lại nền nếu bản đó đã cũ hơn [_cacheTtl].
/// - Chỉ một yêu cầu chạy một lúc; đổi bộ lọc/tài khoản hủy yêu cầu cũ, và kết
///   quả đến muộn của bộ lọc khác bị bỏ ([_session]) nên không lẫn dữ liệu.
/// - Tải thêm bị lỗi thì dừng tự tải tiếp (tránh gọi liên tục khi mất mạng);
///   người dùng bấm "Thử lại" mới tải lại.
class TransactionHistoryController extends Notifier<TransactionHistoryState> {
  static const _pageSize = 30;
  static const _cacheTtl = Duration(seconds: 30);
  CancelToken? _token;
  int _session = 0;
  final Map<TransactionFilter, TransactionHistoryState> _filterCache = {};
  final Map<TransactionFilter, DateTime> _loadedAt = {};

  @override
  TransactionHistoryState build() {
    final userId = ref.watch(authSessionUserIdProvider);
    _cancelRunning('Phiên đăng nhập đã thay đổi');
    _filterCache.clear();
    _loadedAt.clear();
    ref.onDispose(() => _token?.cancel());
    if (userId == null || userId.isEmpty) {
      return const TransactionHistoryState();
    }
    Future.microtask(() {
      if (ref.mounted && ref.read(authSessionUserIdProvider) == userId) {
        refresh();
      }
    });
    return const TransactionHistoryState(isLoading: true);
  }

  void _cancelRunning(String reason) {
    _token?.cancel(reason);
    _token = null;
    _session++;
  }

  Future<void> refresh() => _load(reset: true);

  /// Mở lại màn hình: chỉ tải lại khi bản đã giữ quá cũ.
  Future<void> refreshIfStale() async {
    if (state.isLoading || state.isLoadingMore) return;
    final loadedAt = _loadedAt[state.filter];
    if (loadedAt == null || DateTime.now().difference(loadedAt) > _cacheTtl) {
      await _load(reset: true);
    }
  }

  Future<void> selectFilter(TransactionFilter filter) async {
    if (filter == state.filter) return;
    _cancelRunning('Đổi bộ lọc');
    final cached = _filterCache[filter];
    if (cached != null) {
      state = cached;
      await refreshIfStale();
      return;
    }
    state = TransactionHistoryState(filter: filter, isLoading: true);
    await _load(reset: true);
  }

  /// Gọi khi cuộn gần cuối. Đang lỗi thì không tự gọi lại (xem [retry]).
  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.isLoading ||
        state.isLoadingMore ||
        state.error != null) {
      return;
    }
    await _load(reset: false);
  }

  /// "Thử lại": tải lại từ đầu nếu chưa có dòng nào, nếu không thì tải tiếp.
  Future<void> retry() => _load(reset: state.rows.isEmpty);

  Future<void> _load({required bool reset}) async {
    final filter = state.filter;
    if (reset) {
      _cancelRunning('Tải lại lịch sử Xu');
      state = state.copyWith(isLoading: true, clearError: true);
    } else {
      state = state.copyWith(isLoadingMore: true, clearError: true);
    }
    final current = _session;
    final token = CancelToken();
    _token = token;
    try {
      final page = await ref
          .read(walletRepositoryProvider)
          .getTransactions(
            filter: filter.apiValue,
            limit: _pageSize,
            offset: reset ? 0 : state.rows.length,
            cancelToken: token,
          );
      if (!ref.mounted || token.isCancelled || current != _session) return;
      final fresh = page.items.map(CoinTransactionRow.of);
      final rows = reset ? fresh.toList() : [...state.rows, ...fresh];
      state = state.copyWith(
        rows: List.unmodifiable(rows),
        total: page.total,
        balance: page.balance,
        totalEarned: page.totalEarned,
        totalSpent: page.totalSpent,
        hasMore: page.hasMore,
        isLoading: false,
        isLoadingMore: false,
        clearError: true,
      );
      _filterCache[filter] = state;
      _loadedAt[filter] = DateTime.now();
    } on DioException catch (error) {
      if (CancelToken.isCancel(error) || current != _session) return;
      _fail(error.message ?? 'Không thể tải lịch sử Xu.');
    } on WalletException catch (error) {
      if (current != _session) return;
      _fail(error.message);
    }
  }

  void _fail(String message) {
    if (!ref.mounted) return;
    state = state.copyWith(
      isLoading: false,
      isLoadingMore: false,
      error: message,
    );
  }
}

final transactionHistoryControllerProvider =
    NotifierProvider<TransactionHistoryController, TransactionHistoryState>(
      TransactionHistoryController.new,
    );
