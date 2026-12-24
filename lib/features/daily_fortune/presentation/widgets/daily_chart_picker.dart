import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../controllers/daily_fortune_controller.dart';
import '../../../horoscope/presentation/widgets/chart_switch_sheet.dart';

/// Nút "Lá số: tên ▾"; chạm để mở danh sách đổi lá số.
class DailyChartChip extends ConsumerWidget {
  const DailyChartChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(
      dailyFortuneControllerProvider.select(
        (s) => (chart: s.selectedChart, count: s.charts.length),
      ),
    );
    final chart = view.chart;
    if (chart == null) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: HeritageCapsButton(
        label: 'Lá số: ${chart.displayName}',
        tone: HeritageTone.gold,
        size: HeritageCapsSize.pill,
        fontSize: 10.5,
        trailing: Icons.expand_more_rounded,
        horizontalPadding: 16,
        onPressed: () => _open(context, ref),
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final state = ref.read(dailyFortuneControllerProvider);
    final picked = await showChartSwitchSheet(
      context,
      charts: state.charts,
      selectedId: state.selectedChart?.id,
      onCreate: () {
        if (context.mounted) context.push(AppRoute.createChart);
      },
    );
    if (picked != null) {
      await ref
          .read(dailyFortuneControllerProvider.notifier)
          .selectChart(picked);
    }
  }
}
