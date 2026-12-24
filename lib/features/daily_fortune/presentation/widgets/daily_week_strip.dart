import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../domain/daily_view.dart';
import '../../../../core/birth/lunar_date.dart';
import '../controllers/daily_fortune_controller.dart';
import '../controllers/daily_ui_providers.dart';

/// Thanh 7 ngày của tuần đang chọn. Chạm để chọn ngày, vuốt ngang để đổi tuần.
/// Âm lịch từng ô tính cục bộ nên không gọi server cho mỗi ngày.
class DailyWeekStrip extends ConsumerWidget {
  const DailyWeekStrip({super.key});

  static const _swipeVelocity = 250.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(dailySelectedDateProvider);
    final controller = ref.read(dailyFortuneControllerProvider.notifier);
    final week = weekOf(selected);
    return RepaintBoundary(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragEnd: (details) {
          final v = details.primaryVelocity ?? 0;
          if (v.abs() < _swipeVelocity) return;
          controller.selectDate(selected.add(Duration(days: v < 0 ? 7 : -7)));
        },
        child: SizedBox(
          height: 76,
          child: Row(
            children: [
              for (var i = 0; i < week.length; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: _DayTile(
                    date: week[i],
                    selected: sameDay(week[i], selected),
                    onTap: () => controller.selectDate(week[i]),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lunar = LunarDate.fromSolar(date).short;
    final ink = selected ? const Color(0xFFFFF9EC) : HeritageColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${weekdayLong(date)} ${date.day} tháng ${date.month}, âm lịch $lunar',
      excludeSemantics: true,
      child: HeritageFrame(
        style: selected
            ? HeritageFrameStyle.tileCrimson
            : HeritageFrameStyle.tile,
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                weekdayShort(date),
                style: HeritageText.sans(
                  size: 9.5,
                  weight: 600,
                  color: ink.withValues(alpha: selected ? .88 : .72),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${date.day}',
                style: HeritageText.serif(size: 13, color: ink, height: 1.2),
              ),
              const SizedBox(height: 2),
              Text(
                lunar,
                style: HeritageText.sans(
                  size: 8.5,
                  weight: 400,
                  color: selected
                      ? const Color(0xFFF2D58A)
                      : HeritageColors.bronze,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
