import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/palm_repository.dart';
import '../../domain/palm_error.dart';
import '../../domain/palm_history_format.dart';
import '../../domain/palm_scan.dart';
import '../../state/palm_history_state.dart';

/// Số lần quét mỗi trang khi tải lịch sử.
const palmHistoryPageSize = 20;

/// Lịch sử các lần quét: dùng chung cho trang "Kết quả cũ" và Kho Lưu Trữ.
///
/// Tự tải trang đầu khi có người dùng đăng nhập; đổi/đăng xuất tài khoản thì
/// dựng lại từ đầu (không để lộ dữ liệu của người trước). Các thao tác ghi
/// (đổi tên, xóa) chỉ sửa danh sách tại chỗ sau khi máy chủ xác nhận.
class PalmHistoryController extends Notifier<PalmHistoryState> {
  CancelToken? _token;
  int _generation = 0;

  @override
  PalmHistoryState build() {
    final userId = ref.watch(authSessionUserIdProvider);
    ref.onDispose(() => _token?.cancel());
    _generation++;
    if (userId == null) return const PalmHistoryState();
    // Chờ build xong rồi mới đổi state.
    Future.microtask(() {
      if (ref.mounted) ensureLoaded();
    });
    return const PalmHistoryState(phase: PalmHistoryPhase.loading);
  }

  PalmRepository get _repo => ref.read(palmRepositoryProvider);

  Future<void>? _inFlight;

  /// Đợi có dữ liệu: đã tải xong thì thôi, đang tải thì chờ lượt đó, chưa thì
  /// tải. Nhiều nơi cùng gọi cũng chỉ tải một lần.
  Future<void> ensureLoaded() async {
    for (var i = 0; i < 3 && !state.isLoaded && !state.hasError; i++) {
      if (ref.read(authSessionUserIdProvider) == null) return;
      await (_inFlight ?? load());
    }
  }

  /// Tải lại từ trang đầu. Đã có dữ liệu thì giữ nguyên trên màn hình trong lúc
  /// tải; tải lỗi thì giữ dữ liệu cũ và báo lỗi.
  Future<void> load() {
    final run = _load();
    _inFlight = run;
    run.whenComplete(() {
      if (identical(_inFlight, run)) _inFlight = null;
    });
    return run;
  }

  Future<void> _load() async {
    if (ref.read(authSessionUserIdProvider) == null) return;
    final generation = ++_generation;
    _token?.cancel();
    final token = _token = CancelToken();
    final hadItems = state.items.isNotEmpty;
    state = state.copyWith(
      phase: hadItems ? state.phase : PalmHistoryPhase.loading,
      refreshing: hadItems,
      loadingMore: false,
      clearError: true,
    );
    try {
      final page = await _repo.history(
        limit: palmHistoryPageSize,
        cancelToken: token,
      );
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        items: page.items,
        total: page.total,
        phase: PalmHistoryPhase.ready,
        refreshing: false,
      );
    } on PalmException catch (error) {
      if (!ref.mounted || generation != _generation) return;
      if (error.kind == PalmErrorKind.cancelled) return;
      state = state.copyWith(
        phase: hadItems ? PalmHistoryPhase.ready : PalmHistoryPhase.error,
        refreshing: false,
        errorMessage: error.message,
      );
    } on Object {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        phase: hadItems ? PalmHistoryPhase.ready : PalmHistoryPhase.error,
        refreshing: false,
        errorMessage: PalmException.of(PalmErrorKind.unknown).message,
      );
    }
  }

  /// Tải trang kế tiếp (khi cuộn tới cuối).
  Future<void> loadMore() async {
    final current = state;
    if (!current.isLoaded || current.loadingMore || !current.hasMore) return;
    final generation = _generation;
    final token = _token ??= CancelToken();
    state = current.copyWith(loadingMore: true, clearError: true);
    try {
      final page = await _repo.history(
        limit: palmHistoryPageSize,
        offset: current.items.length,
        cancelToken: token,
      );
      if (!ref.mounted || generation != _generation) return;
      final known = {for (final s in state.items) s.scanId};
      state = state.copyWith(
        items: [
          ...state.items,
          ...page.items.where((s) => !known.contains(s.scanId)),
        ],
        total: page.total,
        loadingMore: false,
      );
    } on PalmException catch (error) {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        loadingMore: false,
        errorMessage: error.kind == PalmErrorKind.cancelled
            ? null
            : error.message,
      );
    } on Object {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        loadingMore: false,
        errorMessage: PalmException.of(PalmErrorKind.unknown).message,
      );
    }
  }

  void _setBusy(String id, bool busy) {
    final next = {...state.busyIds};
    busy ? next.add(id) : next.remove(id);
    state = state.copyWith(busyIds: next);
  }

  /// Đổi tên một lần quét. Ném [PalmException] khi thất bại.
  Future<void> rename(String scanId, String title) async {
    final clean = title.trim();
    if (clean.isEmpty || clean.length > palmTitleMaxLength) {
      throw PalmException.of(PalmErrorKind.unknown);
    }
    if (state.busyIds.contains(scanId)) return;
    _setBusy(scanId, true);
    try {
      final updated = await _repo.rename(scanId, clean);
      if (!ref.mounted) return;
      state = state.copyWith(
        items: [
          for (final s in state.items)
            if (s.scanId == scanId) s.copyWith(title: updated.title) else s,
        ],
      );
    } finally {
      if (ref.mounted) _setBusy(scanId, false);
    }
  }

  /// Xóa một lần quét (ảnh + luận giải) trên máy chủ rồi bỏ khỏi danh sách.
  /// Ném [PalmException] khi thất bại.
  Future<void> remove(String scanId) async {
    if (state.busyIds.contains(scanId)) return;
    _setBusy(scanId, true);
    try {
      await _repo.delete(scanId);
      if (ref.mounted) removeLocal(scanId);
    } finally {
      if (ref.mounted) _setBusy(scanId, false);
    }
  }

  /// Bỏ một lần quét khỏi danh sách (đã xóa ở nơi khác, vd. màn kết quả).
  void removeLocal(String scanId) {
    if (!state.items.any((s) => s.scanId == scanId)) return;
    state = state.copyWith(
      items: [
        for (final s in state.items)
          if (s.scanId != scanId) s,
      ],
      total: state.total > 0 ? state.total - 1 : 0,
    );
  }

  /// Xóa toàn bộ lần quét của tài khoản. Ném [PalmException] khi thất bại.
  Future<int> removeAll() async {
    final deleted = await _repo.deleteAll();
    if (ref.mounted) {
      _token?.cancel();
      _generation++;
      state = const PalmHistoryState(phase: PalmHistoryPhase.ready);
    }
    return deleted;
  }
}

final palmHistoryProvider =
    NotifierProvider<PalmHistoryController, PalmHistoryState>(
      PalmHistoryController.new,
      retry: (_, _) => null,
    );

/// Lọc theo từ khoá cho Kho Lưu Trữ.
List<PalmScanSummary> filterPalmScans(PalmHistoryState state, String query) =>
    searchPalmScans(state.items, query);
