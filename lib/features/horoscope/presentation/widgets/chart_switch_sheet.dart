import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../ai_chat/presentation/state/ai_chat_launcher_suppression.dart';
import '../../domain/saved_chart.dart';

/// Bảng chọn/đổi nhanh lá số theo khung bottom sheet v15 (BS-07). Trả lá số
/// được chọn, hoặc `null` khi đóng bảng hay chuyển sang lập lá số mới.
///
/// [subtitleOf] quyết định dòng phụ của mỗi hàng (mặc định: bản mệnh).
Future<SavedChart?> showChartSwitchSheet(
  BuildContext context, {
  required List<SavedChart> charts,
  required String? selectedId,
  required VoidCallback onCreate,
  String title = 'Chọn lá số xem vận hạn',
  String Function(SavedChart chart)? subtitleOf,
}) {
  final container = ProviderScope.containerOf(context);
  // Nút AI nổi nằm trên mọi route nên sẽ che nút "Lập lá số mới".
  container.read(aiChatLauncherSuppressionProvider.notifier).acquire();
  // Dựng widget một lần: `builder` của route bị gọi lại mỗi khung hoạt ảnh.
  final sheet = _ChartPickerSheet(
    title: title,
    charts: charts,
    selectedId: selectedId,
    onCreate: onCreate,
    subtitleOf: subtitleOf ?? _menhOf,
  );
  return showModalBottomSheet<SavedChart>(
    context: context,
    // Phủ cả thanh tab đáy của khung ứng dụng.
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .85,
    ),
    builder: (_) => sheet,
  ).whenComplete(
    () => container.read(aiChatLauncherSuppressionProvider.notifier).release(),
  );
}

String _menhOf(SavedChart chart) => chart.menh?.trim() ?? '';

class _ChartPickerSheet extends StatelessWidget {
  const _ChartPickerSheet({
    required this.title,
    required this.charts,
    required this.selectedId,
    required this.onCreate,
    required this.subtitleOf,
  });

  final String title;
  final List<SavedChart> charts;
  final String? selectedId;
  final VoidCallback onCreate;
  final String Function(SavedChart chart) subtitleOf;

  @override
  Widget build(BuildContext context) => HeritageSheetFrame(
    title: title,
    child: Flexible(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: charts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final chart = charts[index];
                return RepaintBoundary(
                  child: _ChartRow(
                    chart: chart,
                    subtitle: subtitleOf(chart),
                    selected: chart.id == selectedId,
                    onTap: () => Navigator.of(context).pop(chart),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: HeritageCapsButton(
              label: 'Lập lá số mới',
              leading: Icons.add_rounded,
              onPressed: () {
                Navigator.of(context).pop();
                onCreate();
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _ChartRow extends StatelessWidget {
  const _ChartRow({
    required this.chart,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final SavedChart chart;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final menh = subtitle;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Lá số ${chart.displayName}${menh.isEmpty ? '' : ', $menh'}',
      excludeSemantics: true,
      // Lá đang xem được viền đỏ son bao quanh để nổi hẳn lên so với các lá khác.
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: selected
              ? Border.all(color: HeritageColors.crimson, width: 1.5)
              : null,
        ),
        child: HeritageFrame(
          style: selected
              ? HeritageFrameStyle.cardCompact
              : HeritageFrameStyle.tile,
          fillWidth: true,
          shadow: false,
          padding: EdgeInsets.fromLTRB(22, 12, 16, 12),
          onTap: onTap,
          child: Row(
            children: [
              _RadioMark(selected: selected),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      chart.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.serif(
                        size: 13.5,
                        weight: 700,
                        color: selected
                            ? HeritageColors.crimson
                            : HeritageColors.ink,
                      ),
                    ),
                    if (menh.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        menh,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HeritageText.sans(
                          size: 11,
                          weight: 400,
                          color: HeritageColors.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (selected)
                const HeritageCapsButton(
                  label: 'Đang xem',
                  size: HeritageCapsSize.pill,
                  fontSize: 10.5,
                  horizontalPadding: 14,
                  decorative: true,
                  onPressed: null,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: selected ? HeritageColors.crimson : HeritageColors.gold,
        width: 1.5,
      ),
    ),
    child: selected
        ? const DecoratedBox(
            decoration: BoxDecoration(
              color: HeritageColors.crimson,
              shape: BoxShape.circle,
            ),
            child: SizedBox(width: 10, height: 10),
          )
        : null,
  );
}
