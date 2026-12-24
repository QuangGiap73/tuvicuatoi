import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/earn_check_in_view.dart';
import '../../providers/earn_providers.dart';
import '../../widgets/check_in_day_cell.dart';
import '../earn_actions.dart';

/// Khối "Chuỗi Điểm Danh Tuần Này": 7 ô ngày, nút điểm danh. Chỉ theo dõi
/// dữ liệu điểm danh nên nhận Xu ở nơi khác không dựng lại khối này.
class EarnCheckInCard extends ConsumerWidget {
  const EarnCheckInCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(earnCheckInProvider);
    if (view == null) return const SizedBox.shrink();
    final busy = ref.watch(earnCheckInBusyProvider);
    final reward = view.claimableReward;
    return RepaintBoundary(
      child: HeritageFrame(
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _Header(view: view),
            const SizedBox(height: 16),
            Row(
              children: [
                for (var i = 0; i < view.cells.length; i++) ...[
                  if (i > 0) const SizedBox(width: 5),
                  Expanded(
                    child: CheckInDayCell(
                      day: view.cells[i].day,
                      status: view.cells[i].status,
                      busy: busy,
                      onClaim: () => EarnActions.checkIn(context, ref),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            HeritageCapsButton(
              label: view.hasCheckedInToday
                  ? 'Đã Điểm Danh Hôm Nay'
                  : busy
                  ? 'Đang điểm danh…'
                  : reward == null || reward <= 0
                  ? 'Điểm Danh Ngay'
                  : 'Điểm Danh Ngay (+$reward Xu)',
              expand: true,
              leading: view.hasCheckedInToday
                  ? Icons.check_rounded
                  : Icons.auto_awesome_outlined,
              onPressed: view.hasCheckedInToday || busy || reward == null
                  ? null
                  : () => EarnActions.checkIn(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.view});

  final EarnCheckInView view;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Chuỗi Điểm Danh Tuần Này',
              style: HeritageText.serif(
                size: 13.5,
                weight: 700,
                color: HeritageColors.crimson,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              view.bonusReward > 0
                  ? 'Đủ ${view.dayCount} ngày liên tiếp nhận thưởng lớn '
                        '+${view.bonusReward} Xu'
                  : 'Điểm danh liên tiếp ${view.dayCount} ngày để nhận thưởng.',
              style: HeritageText.sans(
                size: 10.5,
                weight: 400,
                color: HeritageColors.inkMuted,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 8),
      HeritageCapsButton(
        label: 'Ngày ${view.streak} / ${view.dayCount}',
        decorative: true,
        size: HeritageCapsSize.pill,
        fontSize: 10,
        horizontalPadding: 14,
        onPressed: null,
      ),
    ],
  );
}
