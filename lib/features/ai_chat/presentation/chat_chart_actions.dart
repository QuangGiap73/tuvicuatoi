import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/text/vietnamese_fold.dart';
import '../../../core/widgets/heritage/heritage_snack.dart';
import '../../horoscope/domain/chart_result.dart';
import '../../horoscope/domain/saved_chart.dart';
import '../../horoscope/presentation/controllers/my_charts_controller.dart';
import '../../horoscope/presentation/widgets/chart_switch_sheet.dart';
import '../../horoscope/presentation/widgets/somenh_chart_actions.dart';
import '../../palace_detail/domain/palace_detail_models.dart';
import '../../palace_detail/presentation/palace_peek_sheet.dart';
import '../domain/ai_chat_message.dart';
import 'controllers/ai_chat_controller.dart';

/// "Đổi lá số" (BS-07): mở bảng chọn từ kho lá số đã lưu rồi nạp lá số đó
/// vào chat. Kho chưa tải thì tải trước để bảng không mở ra trống.
Future<void> pickChatChart(BuildContext context, WidgetRef ref) async {
  await _ensureChartsLoaded(ref);
  if (!context.mounted) return;
  final picked = await showChartSwitchSheet(
    context,
    title: 'Đổi Nhanh Lá Số',
    charts: ref.read(myChartsControllerProvider).charts,
    selectedId: ref.read(aiChatControllerProvider).selectedChart?.id,
    subtitleOf: _subtitle,
    onCreate: () {
      if (context.mounted) context.push(AppRoute.createChart);
    },
  );
  if (picked == null) return;
  await ref.read(aiChatControllerProvider.notifier).selectChart(picked);
}

/// Chờ kho lá số tải xong. Kho tự tải khi vừa được dùng lần đầu, nên nếu đang
/// tải thì chờ chính lượt đó thay vì gọi thêm (lượt mới sẽ hủy lượt đang chạy).
Future<void> _ensureChartsLoaded(WidgetRef ref) async {
  final state = ref.read(myChartsControllerProvider);
  if (state.charts.isNotEmpty) return;
  if (!state.isLoading) {
    await ref.read(myChartsControllerProvider.notifier).load();
  }
  if (!ref.read(myChartsControllerProvider).isLoading) return;
  final done = Completer<void>();
  final subscription = ref.listenManual(myChartsControllerProvider, (_, next) {
    if (!next.isLoading && !done.isCompleted) done.complete();
  });
  try {
    await done.future.timeout(const Duration(seconds: 15));
  } on TimeoutException {
    // Mở bảng với những gì đã có thay vì treo nút "Đổi lá số".
  } finally {
    subscription.close();
  }
}

String _subtitle(SavedChart chart) {
  final hour = chart.hourBranch?.trim() ?? '';
  final parts = [
    chart.solarDate.trim(),
    if (hour.isNotEmpty)
      hour.toLowerCase().startsWith('giờ ') ? hour : 'Giờ $hour',
  ].where((part) => part.isNotEmpty);
  final text = parts.join(' · ');
  return text.isEmpty ? (chart.menh?.trim() ?? '') : text;
}

/// "Soi cung X →" dưới câu trả lời: mở bảng Soi cung (BS-02) của cung mà câu
/// hỏi tập trung vào, dựng từ chính dữ liệu lá số đang trò chuyện.
void soiCungFromMessage(
  BuildContext context,
  WidgetRef ref,
  AiChatMessage message,
) {
  final palaceName = message.palace;
  final detail = ref.read(aiChatControllerProvider).selectedChartDetail;
  if (palaceName == null || detail == null) return;
  ChartPalace? palace;
  ChartResult? chart;
  try {
    chart = ChartResult.fromJson(detail.chartData);
    final wanted = foldVietnamese(palaceName.trim());
    for (final item in chart.palaces) {
      if (foldVietnamese(item.name.trim()) == wanted) palace = item;
    }
  } catch (_) {
    chart = null;
  }
  if (chart == null || palace == null) {
    showHeritageSnack(context, 'Chưa tìm thấy cung này trên lá số.');
    return;
  }
  showPalacePeekSheet(
    context,
    detail: PalaceDetailContext(
      chart: chart,
      palace: palace,
      chartId: detail.summary.id,
    ),
    onRead: () {
      if (context.mounted) {
        SoMenhChartActions.open(context, ref, detail.summary);
      }
    },
  );
}
