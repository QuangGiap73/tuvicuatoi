import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../home/presentation/controllers/home_clock.dart';
import '../../domain/daily_view.dart';
import '../../domain/fortune_hour.dart';
import '../../domain/hour_branch.dart';
import '../controllers/daily_ui_providers.dart';

/// Lưới giờ Hoàng Đạo trong thẻ gỗ gụ. Mặc định chỉ giờ tốt, có nút xem đủ 12
/// canh giờ. Ô của canh giờ hiện tại (khi đang xem hôm nay) tô đỏ son.
class DailyHoursCard extends ConsumerWidget {
  const DailyHoursCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fortune = ref.watch(dailyFortuneDataProvider);
    final hours = fortune?.hours ?? const <FortuneHour>[];
    if (hours.isEmpty) return const SizedBox.shrink();
    final showAll = ref.watch(dailyShowAllHoursProvider);
    final auspicious = hours.where((h) => h.isAuspicious).toList();
    final shown = showAll ? hours : auspicious;

    final selected = ref.watch(dailySelectedDateProvider);
    final isToday = sameDay(selected, ref.watch(homeDayProvider));
    final now = isToday ? ref.watch(homeHourBranchProvider) : null;

    return HeritageDarkPanel(
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const HeritageIcon(
                HeritageIcons.sun,
                size: 14,
                color: Color(0xFFF2CE74),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  showAll
                      ? '12 Canh Giờ'
                      : '${auspicious.length} Giờ Hoàng Đạo',
                  style: HeritageText.serif(
                    size: 12.5,
                    color: const Color(0xFFFFF6E0),
                  ),
                ),
              ),
              if (now != null)
                HeritageCapsButton(
                  label: 'Đang: Giờ ${now.label}',
                  tone: HeritageTone.gold,
                  size: HeritageCapsSize.pill,
                  fontSize: 9.5,
                  horizontalPadding: 16,
                  onPressed: null,
                  decorative: true,
                ),
            ],
          ),
          const SizedBox(height: 10),
          _HourGrid(hours: shown, current: now),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () =>
                ref.read(dailyShowAllHoursProvider.notifier).toggle(),
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              showAll ? 'Chỉ xem giờ Hoàng Đạo' : 'Xem đủ 12 canh giờ',
              style: HeritageText.sans(
                size: 10.5,
                weight: 700,
                color: const Color(0xFFF0CF82),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HourGrid extends StatelessWidget {
  const _HourGrid({required this.hours, required this.current});

  final List<FortuneHour> hours;
  final HourBranch? current;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < hours.length; i += 3) {
      if (i > 0) rows.add(const SizedBox(height: 6));
      rows.add(
        Row(
          children: [
            for (var j = 0; j < 3; j++) ...[
              if (j > 0) const SizedBox(width: 6),
              Expanded(
                child: i + j < hours.length
                    ? _HourTile(
                        hour: hours[i + j],
                        isNow:
                            current != null &&
                            HourBranch.tryParse(hours[i + j].branch) == current,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    }
    return Column(children: rows);
  }
}

class _HourTile extends StatelessWidget {
  const _HourTile({required this.hour, required this.isNow});

  final FortuneHour hour;
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final sub = hour.affinityLabel?.trim().isNotEmpty == true
        ? compactAffinity(hour.affinityLabel!)
        : hour.starName;
    final dim = !hour.isAuspicious && !isNow;
    return HeritageFrame(
      style: isNow
          ? HeritageFrameStyle.plaque
          : HeritageFrameStyle.cardDarkTile,
      shadow: false,
      // Lề trong ≥ viền 14dp của khung để chữ không đè lên viền vàng.
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                hourTileLabel(hour),
                maxLines: 1,
                style: HeritageText.serif(
                  size: 10.5,
                  color: isNow
                      ? const Color(0xFFFFF9EC)
                      : dim
                      ? const Color(0xFFBBA987)
                      : const Color(0xFFF6E7CA),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HeritageText.sans(
                size: 8.5,
                weight: 400,
                color: isNow
                    ? const Color(0xFFFFE6A3)
                    : dim
                    ? const Color(0xFF9C8A68)
                    : const Color(0xFFD9B66C),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
