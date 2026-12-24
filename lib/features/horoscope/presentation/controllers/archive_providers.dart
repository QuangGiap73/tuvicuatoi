import 'package:flutter_riverpod/flutter_riverpod.dart';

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

/// Lá số hiển thị trong kho: áp bộ lọc trụ cột và từ khoá. Bộ lọc của trụ
/// chưa có dữ liệu cho danh sách rỗng.
final archiveChartsProvider = Provider<List<SavedChart>>((ref) {
  final filter = ref.watch(archiveFilterProvider);
  if (!filter.hasData) return const [];
  final charts = ref.watch(myChartsControllerProvider.select((s) => s.charts));
  return searchCharts(charts, ref.watch(archiveQueryProvider));
});

/// Số lá số đã lưu (không phụ thuộc bộ lọc).
final savedChartCountProvider = Provider<int>(
  (ref) => ref.watch(myChartsControllerProvider.select((s) => s.charts.length)),
);
