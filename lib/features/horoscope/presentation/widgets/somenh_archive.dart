import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/router/auth_route_policy.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_seal.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/saved_chart.dart';
import '../controllers/archive_providers.dart';
import '../controllers/my_charts_controller.dart';
import 'somenh_chart_actions.dart';

/// Danh sách lá số của Kho Lưu Trữ (sliver, dựng lười), kèm các trạng thái
/// rỗng/lỗi/đang tải.
class SoMenhArchiveList extends ConsumerWidget {
  const SoMenhArchiveList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(authSessionUserIdProvider) != null;
    final filter = ref.watch(archiveFilterProvider);
    final view = ref.watch(
      myChartsControllerProvider.select(
        (s) => (
          loading: s.isLoading,
          error: s.errorMessage,
          total: s.charts.length,
        ),
      ),
    );
    final charts = ref.watch(archiveChartsProvider);
    final query = ref.watch(archiveQueryProvider).trim();

    Widget? note;
    if (!filter.hasData) {
      note = _Note(
        title: '${filter.label} sắp ra mắt',
        message:
            'Mô-đun này đang được hoàn thiện. Khi ra mắt, kết quả của bạn sẽ '
            'được lưu và đồng bộ tại đây.',
      );
    } else if (!signedIn) {
      note = _Note(
        title: 'Đăng nhập để lưu trữ trọn đời',
        message:
            'Lá số, quẻ, bản quét và giấc mơ của bạn sẽ được đồng bộ theo tài khoản.',
        action: 'Đăng nhập',
        onAction: () =>
            context.push(AuthRoutePolicy.loginLocation(AppRoute.horoscope)),
      );
    } else if (view.loading && view.total == 0) {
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
    } else if (view.error != null && view.total == 0) {
      note = _Note(
        title: 'Chưa tải được kho lưu trữ',
        message: view.error!,
        action: 'Thử lại',
        onAction: () => ref.read(myChartsControllerProvider.notifier).load(),
      );
    } else if (view.total == 0) {
      note = _Note(
        title: 'Chưa có lá số nào',
        message: 'Lập lá số đầu tiên để bắt đầu Bản Mệnh của bạn.',
        action: 'Lập lá số',
        onAction: () => context.push(AppRoute.createChart),
      );
    } else if (charts.isEmpty) {
      note = _Note(
        title: 'Không tìm thấy',
        message: 'Không có lá số nào khớp với "$query".',
      );
    }
    if (note != null) return SliverToBoxAdapter(child: note);

    // Dựng lười: chỉ các thẻ đang hiện trên màn hình được tạo và vẽ.
    return SliverList.builder(
      itemCount: charts.length,
      findChildIndexCallback: (key) {
        final id = (key as ValueKey<String>).value;
        final index = charts.indexWhere((c) => c.id == id);
        return index < 0 ? null : index;
      },
      itemBuilder: (_, i) => Padding(
        key: ValueKey(charts[i].id),
        padding: const EdgeInsets.only(bottom: 8),
        child: _ChartTile(chart: charts[i]),
      ),
    );
  }
}

class _ChartTile extends ConsumerWidget {
  const _ChartTile({required this.chart});
  final SavedChart chart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sub = [
      chart.solarDate,
      chart.menh,
    ].where((e) => e != null && e.trim().isNotEmpty).join(' · ');
    final badge = chart.element;
    final deleting = ref.watch(
      myChartsControllerProvider.select((s) => s.deletingId == chart.id),
    );
    return RepaintBoundary(
      child: Opacity(
        opacity: deleting ? .5 : 1,
        child: GestureDetector(
          onLongPress: deleting
              ? null
              : () => SoMenhChartActions.showMenu(context, ref, chart),
          child: HeritageFrame(
            style: HeritageFrameStyle.cardCompact,
            fillWidth: true,
            padding: const EdgeInsets.fromLTRB(22, 14, 18, 16),
            onTap: deleting
                ? null
                : () => SoMenhChartActions.open(context, ref, chart),
            child: Row(
              children: [
                const HeritageSeal(icon: HeritageIcons.pillarTuvi, size: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        chart.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HeritageText.serif(size: 12, height: 1.25),
                      ),
                      if (sub.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HeritageText.sans(
                            size: 10,
                            weight: 400,
                            color: HeritageColors.inkMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (badge.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  _Badge(badge),
                ],
                const SizedBox(width: 6),
                const HeritageIcon(
                  HeritageIcons.chevronRight,
                  size: 13,
                  color: HeritageColors.bronze,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFBF0), Color(0xFFF3E2BA)],
      ),
      border: Border.all(color: const Color(0xB3C9A35B)),
    ),
    child: Text(
      text,
      style: HeritageText.sans(
        size: 9.5,
        weight: 700,
        color: HeritageColors.crimson,
      ),
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note({
    required this.title,
    required this.message,
    this.action,
    this.onAction,
  });

  final String title;
  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.cardCompact,
    fillWidth: true,
    padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: HeritageText.serif(size: 13.5, color: HeritageColors.crimson),
        ),
        const SizedBox(height: 6),
        Text(
          message,
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 11,
            weight: 400,
            color: HeritageColors.inkLabel,
            height: 1.5,
          ),
        ),
        if (action != null) ...[
          const SizedBox(height: 12),
          HeritageCapsButton(
            label: action!,
            size: HeritageCapsSize.pill,
            fontSize: 11,
            onPressed: onAction,
          ),
        ],
      ],
    ),
  );
}
