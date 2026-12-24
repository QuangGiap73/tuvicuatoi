import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../interpretation/presentation/controllers/interpretation_controller.dart';
import 'widgets/quick_chart_sheet.dart';

/// Mở BS-07 và xử lý lựa chọn: chọn lá số thì mở lá số đó (trừ khi đang xem
/// chính nó); "+ Lập Lá Số Mới" gọi [onCreate] (mặc định mở form lập lá số).
Future<void> openQuickChartSwitcher(
  BuildContext context,
  WidgetRef ref, {
  String? currentChartId,
  VoidCallback? onCreate,
}) async {
  final choice = await showQuickChartSheet(
    context,
    currentChartId: currentChartId,
  );
  if (!context.mounted || choice == null) return;
  switch (choice) {
    case QuickChartPicked(:final chart):
      if (chart.id == currentChartId) return;
      ref.read(interpretationControllerProvider.notifier).openSaved(chart);
      context.push(AppRoute.chartResult, extra: true);
    case QuickChartCreate():
      if (onCreate != null) {
        onCreate();
      } else {
        context.push(AppRoute.createChart);
      }
  }
}
