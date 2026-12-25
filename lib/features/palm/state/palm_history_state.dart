import 'package:flutter/foundation.dart';

import '../domain/palm_scan.dart';

enum PalmHistoryPhase { idle, loading, ready, error }

/// Danh sách lần quét đã lưu của người dùng hiện tại.
@immutable
class PalmHistoryState {
  const PalmHistoryState({
    this.items = const [],
    this.total = 0,
    this.phase = PalmHistoryPhase.idle,
    this.loadingMore = false,
    this.refreshing = false,
    this.errorMessage,
    this.busyIds = const {},
  });

  final List<PalmScanSummary> items;

  /// Tổng số lần quét trên máy chủ (có thể lớn hơn số đã tải).
  final int total;
  final PalmHistoryPhase phase;
  final bool loadingMore;
  final bool refreshing;
  final String? errorMessage;

  /// Các lần quét đang được đổi tên / xóa (khoá thao tác lặp, mờ thẻ).
  final Set<String> busyIds;

  bool get isLoading => phase == PalmHistoryPhase.loading;
  bool get hasError => phase == PalmHistoryPhase.error;
  bool get isLoaded => phase == PalmHistoryPhase.ready;
  bool get hasMore => items.length < total;
  bool get isEmpty => items.isEmpty;

  PalmHistoryState copyWith({
    List<PalmScanSummary>? items,
    int? total,
    PalmHistoryPhase? phase,
    bool? loadingMore,
    bool? refreshing,
    String? errorMessage,
    bool clearError = false,
    Set<String>? busyIds,
  }) => PalmHistoryState(
    items: items ?? this.items,
    total: total ?? this.total,
    phase: phase ?? this.phase,
    loadingMore: loadingMore ?? this.loadingMore,
    refreshing: refreshing ?? this.refreshing,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    busyIds: busyIds ?? this.busyIds,
  );
}
