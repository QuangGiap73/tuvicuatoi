import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/heritage/falling_petals.dart';
import '../../../core/widgets/heritage/heritage_background.dart';
import '../domain/daily_view.dart';
import 'controllers/daily_fortune_controller.dart';
import 'controllers/daily_ui_providers.dart';
import 'widgets/daily_calendar_section.dart';
import 'widgets/daily_checkin_card.dart';
import 'widgets/daily_header.dart';
import 'widgets/daily_hours_card.dart';
import 'widgets/daily_personal_section.dart';
import 'widgets/daily_tab_switch.dart';
import 'widgets/daily_week_strip.dart';

/// TAB-02 Lịch Ngày: thanh ngày, hai chế độ (Vận Cá Nhân / Lịch Vạn Niên),
/// lưới giờ Hoàng Đạo và khối Điểm Danh 7 ngày.
class DailyFortunePage extends ConsumerWidget {
  const DailyFortunePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final media = MediaQuery.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: HeritageBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Material(
              type: MaterialType.transparency,
              child: RefreshIndicator(
                color: const Color(0xFF7D1E16),
                onRefresh: () => ref
                    .read(dailyFortuneControllerProvider.notifier)
                    .load(force: true),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        14,
                        media.padding.top + 18,
                        14,
                        // Chừa chỗ để khối cuối cuộn lên khỏi nút Chat AI nổi.
                        media.padding.bottom + 72,
                      ),
                      sliver: SliverList.list(
                        children: const [
                          DailyHeader(),
                          SizedBox(height: 14),
                          DailyWeekStrip(),
                          SizedBox(height: 12),
                          DailyTabSwitch(),
                          SizedBox(height: 12),
                          _TabBody(),
                          SizedBox(height: 12),
                          DailyHoursCard(),
                          SizedBox(height: 12),
                          DailyCheckInCard(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const FallingPetals(count: 9),
          ],
        ),
      ),
    );
  }
}

class _TabBody extends ConsumerWidget {
  const _TabBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(dailyTabProvider);
    if (tab == DailyTab.personal) return const DailyPersonalSection();
    final fortune = ref.watch(dailyFortuneDataProvider);
    if (fortune == null) return const DailyPersonalSection();
    return DailyCalendarSection(fortune: fortune);
  }
}
