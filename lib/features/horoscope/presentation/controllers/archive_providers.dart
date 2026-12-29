import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../kinh_dich/domain/kd_journal.dart';
import '../../../kinh_dich/domain/kd_reading.dart';
import '../../../kinh_dich/presentation/providers/kd_journal_provider.dart';
import '../../../palm/domain/palm_history_format.dart';
import '../../../palm/domain/palm_scan.dart';
import '../../../palm/presentation/providers/palm_history_provider.dart';
import '../../domain/archive.dart';
import '../../domain/saved_chart.dart';
import 'my_charts_controller.dart';

/// Chip lọc đang chọn của Kho Lưu Trữ.
class ArchiveFilterController extends Notifier<ArchiveFilter> {
  @override
  ArchiveFilter build() => ArchiveFilter.all;

  void select(ArchiveFilter filter) => state = filter;
}

final archiveFilterProvider =
    NotifierProvider<ArchiveFilterController, ArchiveFilter>(
      ArchiveFilterController.new,
    );

/// Từ khoá tìm kiếm.
class ArchiveQueryController extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final archiveQueryProvider = NotifierProvider<ArchiveQueryController, String>(
  ArchiveQueryController.new,
);

/// Lá số hiển thị trong kho: áp bộ lọc trụ cột và từ khoá. Bộ lọc không liên
/// quan tới Tử Vi cho danh sách rỗng.
final archiveChartsProvider = Provider<List<SavedChart>>((ref) {
  final filter = ref.watch(archiveFilterProvider);
  if (!filter.showsCharts) return const [];
  final charts = ref.watch(myChartsControllerProvider.select((s) => s.charts));
  return searchCharts(charts, ref.watch(archiveQueryProvider));
});

/// Số lá số đã lưu (không phụ thuộc bộ lọc).
final savedChartCountProvider = Provider<int>(
  (ref) => ref.watch(myChartsControllerProvider.select((s) => s.charts.length)),
);

/// Lần quét Tuệ Chỉ hiển thị trong kho (bộ lọc "Tất cả" hoặc "Chỉ Tay").
final archivePalmProvider = Provider<List<PalmScanSummary>>((ref) {
  if (!ref.watch(archiveFilterProvider).showsPalm) return const [];
  final items = ref.watch(palmHistoryProvider.select((s) => s.items));
  return searchPalmScans(items, ref.watch(archiveQueryProvider));
});

/// Số lần quét Tuệ Chỉ đã lưu (không phụ thuộc bộ lọc).
final savedPalmCountProvider = Provider<int>(
  (ref) => ref.watch(palmHistoryProvider.select((s) => s.items.length)),
);

/// Lá quẻ trong Sổ Quẻ hiển thị trong kho (bộ lọc "Tất cả" hoặc "Sổ Quẻ"), lọc
/// theo từ khoá trên các quẻ đã tải.
final archiveKdProvider = Provider<List<KdReadingSummary>>((ref) {
  if (!ref.watch(archiveFilterProvider).showsKd) return const [];
  final items = ref.watch(kdJournalProvider.select((s) => s.items));
  return searchKdReadings(items, ref.watch(archiveQueryProvider));
});

/// Số lá quẻ đã lưu trong Sổ Quẻ (không phụ thuộc bộ lọc).
final savedKdCountProvider = Provider<int>(
  (ref) => ref.watch(kdJournalProvider.select((s) => s.totalAll)),
);
