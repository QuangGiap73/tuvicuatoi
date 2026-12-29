import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/kinh_dich_repository.dart';
import '../../domain/kd_error.dart';
import '../../domain/kd_reading.dart';
import '../../state/kd_journal_state.dart';

/// Số quẻ mỗi trang của Sổ Quẻ.
const kdJournalPageSize = 20;

/// Sổ Quẻ đã lưu: dùng chung cho tab "Sổ Quẻ" và Kho Lưu Trữ.
///
/// Khách không gọi máy chủ. Đổi hoặc đăng xuất tài khoản thì dựng lại từ đầu
/// (không để lộ quẻ của người trước). Xóa chỉ sửa danh sách sau khi máy chủ
/// xác nhận.
class KdJournalController extends Notifier<KdJournalState> {
  CancelToken? _token;
  int _generation = 0;
  Future<void>? _inFlight;

  @override
  KdJournalState build() {
    final userId = ref.watch(authSessionUserIdProvider);
    ref.onDispose(() => _token?.cancel());
    _generation++;
    if (userId == null) return const KdJournalState();
    Future.microtask(() {
      if (ref.mounted) ensureLoaded();
    });
    return const KdJournalState(phase: KdJournalPhase.loading);
  }

  KinhDichRepository get _repo => ref.read(kinhDichRepositoryProvider);

  /// Đã tải thì thôi, đang tải thì chờ, chưa thì tải. Nhiều nơi gọi cùng lúc
  /// cũng chỉ tải một lần.
  Future<void> ensureLoaded() async {
    if (ref.read(authSessionUserIdProvider) == null) return;
    if (state.isLoaded) return;
    await (_inFlight ?? load());
  }

  /// Tải lại từ trang đầu. Đã có dữ liệu thì giữ trên màn hình trong lúc tải;
  /// lỗi thì giữ dữ liệu cũ và báo lỗi.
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
    final filter = state.filter;
    state = state.copyWith(
      phase: hadItems ? state.phase : KdJournalPhase.loading,
      refreshing: hadItems,
      loadingMore: false,
      clearError: true,
    );
    try {
      final page = await _repo.readings(
        domain: filter.domain,
        method: filter.method,
        query: filter.query,
        pageSize: kdJournalPageSize,
        cancelToken: token,
      );
      if (!ref.mounted || generation != _generation) return;
      state = _withPage(page, replace: true);
    } on KdException catch (e) {
      if (!ref.mounted || generation != _generation) return;
      if (e.kind == KdErrorKind.cancelled) return;
      state = state.copyWith(
        phase: hadItems ? KdJournalPhase.ready : KdJournalPhase.error,
        refreshing: false,
        error: e,
      );
    }
  }

  KdJournalState _withPage(KdReadingPage page, {required bool replace}) {
    final known = replace ? <String>{} : {for (final r in state.items) r.id};
    final items = replace
        ? page.items
        : [...state.items, ...page.items.where((r) => !known.contains(r.id))];
    // Bộ đếm theo lĩnh vực / cách gieo chỉ lấy khi đang xem toàn bộ, để các
    // chip lọc không biến mất sau khi chọn một chip.
    final unfiltered = state.filter.isEmpty;
    return state.copyWith(
      phase: KdJournalPhase.ready,
      items: items,
      total: page.total,
      totalAll: page.totalAll,
      page: page.page,
      pageSize: page.pageSize,
      countsByDomain: unfiltered ? page.countsByDomain : null,
      countsByMethod: unfiltered ? page.countsByMethod : null,
      loadingMore: false,
      refreshing: false,
      clearError: true,
    );
  }

  /// Trang kế tiếp (khi cuộn tới cuối).
  Future<void> loadMore() async {
    final current = state;
    if (!current.hasMore || current.loadingMore || current.refreshing) return;
    final generation = _generation;
    final token = _token ??= CancelToken();
    final filter = current.filter;
    state = current.copyWith(loadingMore: true, clearError: true);
    try {
      final page = await _repo.readings(
        domain: filter.domain,
        method: filter.method,
        query: filter.query,
        page: current.page + 1,
        pageSize: kdJournalPageSize,
        cancelToken: token,
      );
      if (!ref.mounted || generation != _generation) return;
      state = _withPage(page, replace: false);
    } on KdException catch (e) {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        loadingMore: false,
        error: e.kind == KdErrorKind.cancelled ? null : e,
      );
    }
  }

  void _setFilter(KdJournalFilter filter) {
    if (filter == state.filter) return;
    state = state.copyWith(filter: filter);
    load();
  }

  void setDomain(String? domain) => _setFilter(
    domain == null
        ? state.filter.copyWith(clearDomain: true)
        : state.filter.copyWith(domain: domain),
  );

  void setMethod(String? method) => _setFilter(
    method == null
        ? state.filter.copyWith(clearMethod: true)
        : state.filter.copyWith(method: method),
  );

  void setQuery(String query) =>
      _setFilter(state.filter.copyWith(query: query.trim()));

  /// Bỏ bộ lọc (khi rời tab Sổ Quẻ) để Kho Lưu Trữ luôn thấy toàn bộ sổ.
  void resetFilter() {
    if (!ref.mounted || state.filter.isEmpty) return;
    state = state.copyWith(filter: const KdJournalFilter());
    load();
  }

  /// Vừa lưu / cập nhật một lá quẻ: tải lại danh sách nếu đã từng tải (chưa
  /// tải thì lần mở sổ đầu sẽ tự lấy bản mới).
  void markStale() {
    if (state.phase == KdJournalPhase.idle || !state.isLoaded) return;
    load();
  }

  /// Xóa một lá quẻ khỏi sổ. Trả lỗi (hoặc `null` khi xong). Danh sách chỉ đổi
  /// sau khi máy chủ xác nhận.
  Future<KdException?> delete(String id) async {
    if (state.deletingIds.contains(id)) return null;
    state = state.copyWith(deletingIds: {...state.deletingIds, id});
    try {
      await _repo.deleteReading(id);
      if (!ref.mounted) return null;
      final items = [
        for (final r in state.items)
          if (r.id != id) r,
      ];
      final remaining = state.deletingIds.where((e) => e != id).toSet();
      state = state.copyWith(
        items: items,
        total: state.total > 0 ? state.total - 1 : 0,
        totalAll: state.totalAll > 0 ? state.totalAll - 1 : 0,
        deletingIds: remaining,
      );
      // Bộ đếm theo chip đã lệch: lấy lại số đúng từ máy chủ.
      load();
      return null;
    } on KdException catch (e) {
      if (!ref.mounted) return e;
      state = state.copyWith(
        deletingIds: state.deletingIds.where((x) => x != id).toSet(),
      );
      // Lá quẻ đã không còn trên máy chủ: coi như xóa xong.
      if (e.kind == KdErrorKind.notFound) {
        load();
        return null;
      }
      return e;
    }
  }
}

final kdJournalProvider = NotifierProvider<KdJournalController, KdJournalState>(
  KdJournalController.new,
);
