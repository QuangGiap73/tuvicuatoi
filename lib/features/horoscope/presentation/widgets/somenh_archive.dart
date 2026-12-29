import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/router/auth_route_policy.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../kinh_dich/presentation/providers/kd_journal_provider.dart';
import '../../../kinh_dich/presentation/widgets/journal/kd_reading_card.dart';
import '../../../kinh_dich/state/kd_hub_state.dart';
import '../../../palm/presentation/providers/palm_history_provider.dart';
import '../../../palm/presentation/widgets/history/palm_scan_tile.dart';
import '../../domain/archive.dart';
import '../controllers/archive_providers.dart';
import '../controllers/my_charts_controller.dart';
import 'somenh_archive_note.dart';
import 'somenh_chart_tile.dart';

/// Danh sách của Kho Lưu Trữ (sliver, dựng lười): lá số Tử Vi và lần quét Tuệ
/// Chỉ, kèm các trạng thái rỗng/lỗi/đang tải.
class SoMenhArchiveList extends ConsumerWidget {
  const SoMenhArchiveList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(authSessionUserIdProvider) != null;
    final filter = ref.watch(archiveFilterProvider);
    final chartsView = ref.watch(
      myChartsControllerProvider.select(
        (s) => (
          loading: s.isLoading,
          error: s.errorMessage,
          total: s.charts.length,
        ),
      ),
    );
    final palmView = ref.watch(
      palmHistoryProvider.select(
        (s) => (
          loading: s.isLoading,
          error: s.hasError ? s.errorMessage : null,
          total: s.items.length,
          more: s.hasMore,
        ),
      ),
    );
    final kdView = ref.watch(
      kdJournalProvider.select(
        (s) => (
          loading: s.isLoading,
          error: s.error?.message,
          total: s.items.length,
          more: s.hasMore,
        ),
      ),
    );
    final kds = ref.watch(archiveKdProvider);
    final charts = ref.watch(archiveChartsProvider);
    final palms = ref.watch(archivePalmProvider);
    final query = ref.watch(archiveQueryProvider).trim();

    final showCharts = filter.showsCharts;
    final showPalm = filter.showsPalm;
    final showKd = filter.showsKd;
    final total =
        (showCharts ? chartsView.total : 0) +
        (showPalm ? palmView.total : 0) +
        (showKd ? kdView.total : 0);
    final loading =
        (showCharts && chartsView.loading && chartsView.total == 0) ||
        (showPalm && palmView.loading && palmView.total == 0) ||
        (showKd && kdView.loading && kdView.total == 0);
    final error =
        showCharts && chartsView.error != null && chartsView.total == 0
        ? chartsView.error
        : showPalm && palmView.error != null && palmView.total == 0
        ? palmView.error
        : showKd && kdView.error != null && kdView.total == 0
        ? kdView.error
        : null;

    Widget? note;
    if (!filter.hasData) {
      note = ArchiveNote(
        title: '${filter.label} sắp ra mắt',
        message:
            'Mô-đun này đang được hoàn thiện. Khi ra mắt, kết quả của bạn sẽ '
            'được lưu và đồng bộ tại đây.',
      );
    } else if (!signedIn) {
      note = ArchiveNote(
        title: 'Đăng nhập để lưu trữ trọn đời',
        message:
            'Lá số, quẻ, bản quét và giấc mơ của bạn sẽ được đồng bộ theo tài khoản.',
        action: 'Đăng nhập',
        onAction: () =>
            context.push(AuthRoutePolicy.loginLocation(AppRoute.horoscope)),
      );
    } else if (total == 0 && loading) {
      note = const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: HeritageColors.crimson,
            ),
          ),
        ),
      );
    } else if (total == 0 && error != null) {
      note = ArchiveNote(
        title: 'Chưa tải được kho lưu trữ',
        message: error,
        action: 'Thử lại',
        onAction: () {
          if (showCharts) ref.read(myChartsControllerProvider.notifier).load();
          if (showPalm) ref.read(palmHistoryProvider.notifier).load();
          if (showKd) ref.read(kdJournalProvider.notifier).load();
        },
      );
    } else if (total == 0) {
      note = filter == ArchiveFilter.kinhDich
          ? ArchiveNote(
              title: 'Chưa có quẻ nào trong sổ',
              message: 'Gieo một quẻ rồi lưu vào Sổ Quẻ để xem lại tại đây.',
              action: 'Gieo quẻ',
              onAction: () => context.push(AppRoute.kinhDich),
            )
          : filter == ArchiveFilter.palm
          ? ArchiveNote(
              title: 'Chưa có lần quét nào',
              message:
                  'Quét bàn tay để xem bản đồ chỉ tay và 16 hồi luận giải.',
              action: 'Quét tay',
              onAction: () => context.push(AppRoute.palm),
            )
          : ArchiveNote(
              title: 'Chưa có lá số nào',
              message: 'Lập lá số đầu tiên để bắt đầu Bản Mệnh của bạn.',
              action: 'Lập lá số',
              onAction: () => context.push(AppRoute.createChart),
            );
    } else if (charts.isEmpty && palms.isEmpty && kds.isEmpty) {
      note = ArchiveNote(
        title: 'Không tìm thấy',
        message: 'Không có mục nào khớp với "$query".',
      );
    }
    if (note != null) return SliverToBoxAdapter(child: note);

    // Dựng lười: chỉ các thẻ đang hiện trên màn hình được tạo và vẽ.
    return SliverMainAxisGroup(
      slivers: [
        if (charts.isNotEmpty)
          SliverList.builder(
            itemCount: charts.length,
            findChildIndexCallback: (key) {
              final id = (key as ValueKey<String>).value;
              final index = charts.indexWhere((c) => c.id == id);
              return index < 0 ? null : index;
            },
            itemBuilder: (_, i) => Padding(
              key: ValueKey(charts[i].id),
              padding: const EdgeInsets.only(bottom: 8),
              child: SoMenhChartTile(chart: charts[i]),
            ),
          ),
        if (palms.isNotEmpty)
          SliverList.builder(
            itemCount: palms.length,
            findChildIndexCallback: (key) {
              final id = (key as ValueKey<String>).value;
              final index = palms.indexWhere((p) => p.scanId == id);
              return index < 0 ? null : index;
            },
            itemBuilder: (_, i) => Padding(
              key: ValueKey(palms[i].scanId),
              padding: const EdgeInsets.only(bottom: 8),
              child: PalmScanTile(scan: palms[i]),
            ),
          ),
        if (kds.isNotEmpty)
          SliverList.builder(
            itemCount: kds.length,
            findChildIndexCallback: (key) {
              final id = (key as ValueKey<String>).value;
              final index = kds.indexWhere((r) => r.id == id);
              return index < 0 ? null : index;
            },
            itemBuilder: (_, i) => Padding(
              key: ValueKey(kds[i].id),
              padding: const EdgeInsets.only(bottom: 8),
              child: KdReadingCard(reading: kds[i]),
            ),
          ),
        if (showKd && kdView.more && query.isEmpty)
          SliverToBoxAdapter(
            child: Center(
              child: TextButton(
                onPressed: () => context.push(
                  '${AppRoute.kinhDich}?tab=${KdHubTab.journal.key}',
                ),
                child: Text(
                  'Xem tất cả Sổ Quẻ',
                  style: HeritageText.sans(
                    size: 11.5,
                    weight: 600,
                    color: HeritageColors.crimson,
                  ),
                ),
              ),
            ),
          ),
        if (showPalm && palmView.more && query.isEmpty)
          SliverToBoxAdapter(
            child: Center(
              child: TextButton(
                onPressed: () => context.push(AppRoute.palmHistory),
                child: Text(
                  'Xem tất cả lần quét Tuệ Chỉ',
                  style: HeritageText.sans(
                    size: 11.5,
                    weight: 600,
                    color: HeritageColors.crimson,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
