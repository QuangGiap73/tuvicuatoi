import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_avatar.dart';
import '../../../../core/widgets/heritage/heritage_background.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/quick_chart.dart';
import '../../domain/saved_chart.dart';
import '../controllers/my_charts_controller.dart';
import '../providers/quick_chart_providers.dart';

/// Kết quả của BS-07.
sealed class QuickChartChoice {
  const QuickChartChoice();
}

/// Người dùng chọn một lá số trong kho.
final class QuickChartPicked extends QuickChartChoice {
  const QuickChartPicked(this.chart);
  final SavedChart chart;
}

/// Người dùng bấm "+ Lập Lá Số Mới".
final class QuickChartCreate extends QuickChartChoice {
  const QuickChartCreate();
}

/// BS-07 "Đổi Nhanh Lá Số": kho lá số đã lưu; [currentChartId] là lá số đang
/// xem (hiện nhãn "Đang xem"). Trả null khi đóng hoặc vuốt xuống.
Future<QuickChartChoice?> showQuickChartSheet(
  BuildContext context, {
  String? currentChartId,
}) => showModalBottomSheet<QuickChartChoice>(
  context: context,
  backgroundColor: Colors.transparent,
  isScrollControlled: true,
  builder: (_) => HeritageSheetFrame(
    title: 'Đổi Nhanh Lá Số',
    child: _QuickChartBody(currentChartId: currentChartId),
  ),
);

class _QuickChartBody extends ConsumerWidget {
  const _QuickChartBody({this.currentChartId});

  final String? currentChartId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(quickChartEntriesProvider);
    final (loading, error) = ref.watch(
      myChartsControllerProvider.select((s) => (s.isLoading, s.errorMessage)),
    );
    final signedIn = ref.watch(
      authControllerProvider.select((a) => a.asData?.value != null),
    );
    final maxListHeight = MediaQuery.sizeOf(context).height * .42;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const HeritageSectionTitle('KHO LÁ SỐ ĐÃ LƯU'),
        const SizedBox(height: 14),
        if (entries.isEmpty)
          _Placeholder(
            loading: loading,
            error: error,
            signedIn: signedIn,
            onRetry: ref.read(myChartsControllerProvider.notifier).load,
          )
        else
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxListHeight),
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: entries.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _ChartRow(
                key: ValueKey(entries[index].chart.id),
                entry: entries[index],
                isCurrent: entries[index].chart.id == currentChartId,
              ),
            ),
          ),
        const SizedBox(height: 14),
        HeritageCapsButton(
          label: '+ Lập Lá Số Mới',
          leading: Icons.auto_awesome_rounded,
          expand: true,
          fontSize: 12,
          onPressed: () => Navigator.of(context).pop(const QuickChartCreate()),
        ),
      ],
    );
  }
}

class _ChartRow extends StatelessWidget {
  const _ChartRow({required this.entry, required this.isCurrent, super.key});

  final QuickChartEntry entry;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Semantics(
      button: true,
      selected: isCurrent,
      label: '${entry.title}. ${entry.subtitle}',
      excludeSemantics: true,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: isCurrent
              ? Border.all(color: HeritageColors.crimson, width: 1.5)
              : null,
          borderRadius: BorderRadius.circular(6),
        ),
        child: HeritageFrame(
          style: HeritageFrameStyle.cardCompact,
          shadow: false,
          fillWidth: true,
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
          onTap: () => Navigator.of(context).pop(QuickChartPicked(entry.chart)),
          child: Row(
            children: [
              HeritageAvatar(initial: entry.initial, size: 38),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.serif(
                        size: 13,
                        color: HeritageColors.crimson,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.sans(
                        size: 10.5,
                        color: HeritageColors.inkMuted,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isCurrent)
                const HeritageCapsButton(
                  label: 'Đang xem',
                  size: HeritageCapsSize.pill,
                  fontSize: 9.5,
                  horizontalPadding: 12,
                  decorative: true,
                  onPressed: null,
                )
              else
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: HeritageColors.bronze,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Khi kho chưa có lá số: đang tải, lỗi (có nút thử lại), chưa đăng nhập hoặc
/// kho trống.
class _Placeholder extends StatelessWidget {
  const _Placeholder({
    required this.loading,
    required this.error,
    required this.signedIn,
    required this.onRetry,
  });

  final bool loading;
  final String? error;
  final bool signedIn;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final style = HeritageText.sans(
      size: 12,
      weight: 600,
      color: HeritageColors.inkMuted,
      height: 1.4,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      child: loading
          ? const SizedBox.square(
              dimension: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: HeritageColors.crimson,
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  error ??
                      (signedIn
                          ? 'Chưa có lá số nào được lưu.\n'
                                'Lập lá số đầu tiên để bắt đầu.'
                          : 'Đăng nhập để xem kho lá số đã lưu của bạn.'),
                  textAlign: TextAlign.center,
                  style: style,
                ),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  HeritageCapsButton(
                    label: 'Thử lại',
                    tone: HeritageTone.gold,
                    size: HeritageCapsSize.pill,
                    onPressed: onRetry,
                  ),
                ],
              ],
            ),
    );
  }
}
