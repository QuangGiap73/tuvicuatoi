import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../horoscope/domain/saved_chart.dart';
import '../../horoscope/presentation/controllers/my_charts_controller.dart';
import '../../horoscope/presentation/widgets/chart_switch_sheet.dart';
import '../domain/palm_viewer.dart';
import 'providers/palm_viewer_providers.dart';

/// Nút "Đổi" của TC-01: chọn hồ sơ của tôi hoặc một lá số đã lưu làm người xem.
Future<void> pickPalmViewer(BuildContext context, WidgetRef ref) async {
  final charts = ref.read(myChartsControllerProvider);
  if (charts.charts.isEmpty && !charts.isLoading) {
    await ref.read(myChartsControllerProvider.notifier).load();
  }
  if (!context.mounted) return;

  final own = ref.read(palmOwnViewerProvider);
  final entries = <SavedChart>[
    if (own != null) _asChart(own),
    ...ref.read(myChartsControllerProvider).charts,
  ];
  final current = ref.read(palmViewerProvider);
  final picked = await showChartSwitchSheet(
    context,
    title: 'Chọn người xem chỉ tay',
    charts: entries,
    selectedId: current?.key,
    subtitleOf: (chart) => chart.id == PalmViewer.ownKey
        ? (own?.detail ?? '')
        : PalmViewer.fromChart(chart).detail,
    onCreate: () {
      if (context.mounted) context.push(AppRoute.createChart);
    },
  );
  if (picked == null) return;
  ref
      .read(palmViewerChoiceProvider.notifier)
      .select(picked.id == PalmViewer.ownKey ? null : picked.id);
}

/// Hồ sơ của tôi hiện cùng danh sách lá số trong bảng chọn.
SavedChart _asChart(PalmViewer own) => SavedChart(
  id: PalmViewer.ownKey,
  name: 'Tôi · ${own.name}',
  gender: own.gender?.label ?? '',
  solarDate: '',
  lunarDate: '',
  createdAt: '',
);
