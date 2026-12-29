import 'package:flutter/foundation.dart';

import '../domain/kd_error.dart';
import '../domain/kd_reading.dart';

enum KdJournalPhase { idle, loading, ready, error }

/// Bộ lọc của Sổ Quẻ (gửi lên máy chủ).
@immutable
class KdJournalFilter {
  const KdJournalFilter({this.domain, this.method, this.query = ''});

  /// Mã lĩnh vực (`cong_danh`, …) hoặc `null` = tất cả.
  final String? domain;
  final String? method;
  final String query;

  bool get isEmpty => domain == null && method == null && query.trim().isEmpty;

  KdJournalFilter copyWith({
    String? domain,
    String? method,
    String? query,
    bool clearDomain = false,
    bool clearMethod = false,
  }) => KdJournalFilter(
    domain: clearDomain ? null : (domain ?? this.domain),
    method: clearMethod ? null : (method ?? this.method),
    query: query ?? this.query,
  );

  @override
  bool operator ==(Object other) =>
      other is KdJournalFilter &&
      other.domain == domain &&
      other.method == method &&
      other.query == query;

  @override
  int get hashCode => Object.hash(domain, method, query);
}

/// Danh sách Sổ Quẻ: dùng chung cho tab "Sổ Quẻ" và Kho Lưu Trữ.
@immutable
class KdJournalState {
  const KdJournalState({
    this.phase = KdJournalPhase.idle,
    this.items = const [],
    this.total = 0,
    this.totalAll = 0,
    this.page = 0,
    this.pageSize = 20,
    this.filter = const KdJournalFilter(),
    this.countsByDomain = const {},
    this.countsByMethod = const {},
    this.loadingMore = false,
    this.refreshing = false,
    this.error,
    this.deletingIds = const {},
  });

  final KdJournalPhase phase;
  final List<KdReadingSummary> items;

  /// Khớp bộ lọc / tất cả quẻ của người dùng.
  final int total;
  final int totalAll;
  final int page;
  final int pageSize;
  final KdJournalFilter filter;
  final Map<String, int> countsByDomain;
  final Map<String, int> countsByMethod;
  final bool loadingMore;
  final bool refreshing;
  final KdException? error;

  /// Các quẻ đang chờ máy chủ xác nhận xóa.
  final Set<String> deletingIds;

  bool get isLoading => phase == KdJournalPhase.loading;
  bool get isLoaded => phase == KdJournalPhase.ready;
  bool get hasError => error != null;
  bool get hasMore => isLoaded && items.length < total;

  /// Người dùng chưa lưu quẻ nào (khác với "bộ lọc không khớp").
  bool get isJournalEmpty => isLoaded && totalAll == 0;

  KdJournalState copyWith({
    KdJournalPhase? phase,
    List<KdReadingSummary>? items,
    int? total,
    int? totalAll,
    int? page,
    int? pageSize,
    KdJournalFilter? filter,
    Map<String, int>? countsByDomain,
    Map<String, int>? countsByMethod,
    bool? loadingMore,
    bool? refreshing,
    KdException? error,
    bool clearError = false,
    Set<String>? deletingIds,
  }) => KdJournalState(
    phase: phase ?? this.phase,
    items: items ?? this.items,
    total: total ?? this.total,
    totalAll: totalAll ?? this.totalAll,
    page: page ?? this.page,
    pageSize: pageSize ?? this.pageSize,
    filter: filter ?? this.filter,
    countsByDomain: countsByDomain ?? this.countsByDomain,
    countsByMethod: countsByMethod ?? this.countsByMethod,
    loadingMore: loadingMore ?? this.loadingMore,
    refreshing: refreshing ?? this.refreshing,
    error: clearError ? null : (error ?? this.error),
    deletingIds: deletingIds ?? this.deletingIds,
  );
}
