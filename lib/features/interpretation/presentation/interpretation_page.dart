import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/router/protected_navigation.dart';
import '../../../core/widgets/heritage/heritage_background.dart';
import '../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../core/widgets/heritage/heritage_scaffold.dart';
import '../domain/reading_catalog_view.dart';
import 'controllers/interpretation_controller.dart';
import 'interpretation_actions.dart';
import 'providers/reading_catalog_providers.dart';
import 'widgets/catalog/reading_card_grid.dart';
import 'widgets/catalog/reading_group_chips.dart';
import 'widgets/catalog/reading_notice.dart';
import 'widgets/catalog/reading_progress_card.dart';
import 'widgets/catalog/reading_tab_switch.dart';

/// TV-03 Mục lục Luận Giải 35 Mục. Trang chỉ ghép các khối; mỗi khối tự theo
/// dõi đúng phần state của nó (xem `reading_catalog_providers.dart`).
class InterpretationPage extends ConsumerWidget {
  const InterpretationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => HeritageScaffold(
    title: 'Luận Giải Lá Số (35 Mục)',
    trailingReserve: 92,
    onBack: () =>
        context.canPop() ? context.pop() : context.go(AppRoute.horoscope),
    trailing: HeritageCapsButton(
      label: 'Hỏi AI',
      size: HeritageCapsSize.pill,
      fontSize: 11,
      horizontalPadding: 14,
      onPressed: () => openAiChat(context, ref),
    ),
    body: const _Body(),
  );
}

class _Body extends ConsumerWidget {
  const _Body();

  static const _side = 14.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stage = ref.watch(readingPageViewProvider.select((v) => v.stage));
    final bottom = MediaQuery.paddingOf(context).bottom + 28;
    final slivers = switch (stage) {
      ReadingStage.ready => const [_Overview(), _Catalog()],
      ReadingStage.missingChart => [_notice(const _MissingChart())],
      ReadingStage.loadingChart => [
        _notice(
          const ReadingNotice(title: 'Đang tải dữ liệu lá số…', loading: true),
        ),
      ],
      ReadingStage.chartUnavailable => [_notice(const _ChartUnavailable())],
    };
    return CustomScrollView(
      // Giữ vị trí cuộn khi quay lại từ màn khác.
      key: const PageStorageKey('interpretation-catalog'),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        ...slivers,
        SliverToBoxAdapter(child: SizedBox(height: bottom)),
      ],
    );
  }

  static Widget _notice(Widget child) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(_side, 24, _side, 0),
    sliver: SliverToBoxAdapter(child: child),
  );
}

/// Phần đầu: chuyển Thiên Bàn/Luận Giải, thẻ tiến độ, chip nhóm.
class _Overview extends ConsumerWidget {
  const _Overview();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(_Body._side, 14, _Body._side, 0),
    sliver: SliverToBoxAdapter(
      child: Column(
        children: [
          const RepaintBoundary(child: ReadingTabSwitch()),
          const SizedBox(height: 14),
          RepaintBoundary(
            child: ReadingProgressCard(
              onUnlockAll: () => ReadingActions.unlockAll(context, ref),
            ),
          ),
          const SizedBox(height: 14),
          const RepaintBoundary(child: ReadingGroupChips()),
          const SizedBox(height: 14),
        ],
      ),
    ),
  );
}

/// Phần thân: thông báo (chưa lưu/lỗi/đang tải), tiêu đề nhóm, lưới thẻ.
class _Catalog extends ConsumerWidget {
  const _Catalog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(readingPageViewProvider);
    final controller = ref.read(interpretationControllerProvider.notifier);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: _Body._side),
      sliver: SliverMainAxisGroup(
        slivers: [
          if (!view.isSaved)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ReadingNotice(
                  title: 'Lá số chưa được lưu',
                  message: 'Lưu lá số vào tài khoản để mở khóa luận giải.',
                  action: view.isSaving ? 'Đang lưu…' : 'Lưu lá số',
                  onAction: view.isSaving
                      ? null
                      : () => ReadingActions.saveChart(context, ref),
                ),
              ),
            ),
          if (view.error != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ReadingNotice(
                  title: 'Chưa tải được luận giải',
                  message: view.error,
                  action: 'Thử lại',
                  onAction: () {
                    controller.loadSections();
                    controller.loadUnlocks();
                    controller.loadInterpretation(force: true);
                  },
                ),
              ),
            ),
          if (view.hasSections) ...[
            const SliverToBoxAdapter(child: _GroupHeading()),
            ReadingCardGrid(
              onOpen: (section) =>
                  ReadingActions.openSection(context, ref, section),
            ),
          ] else if (view.isLoadingSections)
            const SliverToBoxAdapter(
              child: ReadingNotice(
                title: 'Đang tải danh mục luận giải…',
                loading: true,
              ),
            )
          else if (view.error == null)
            const SliverToBoxAdapter(
              child: ReadingNotice(
                title: 'Chưa có danh mục luận giải',
                message: 'Máy chủ chưa trả về các mục luận giải cho lá số này.',
              ),
            ),
        ],
      ),
    );
  }
}

class _GroupHeading extends ConsumerWidget {
  const _GroupHeading();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(readingSelectedTabProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Center(child: HeritageSectionTitle(tab.heading)),
    );
  }
}

class _MissingChart extends StatelessWidget {
  const _MissingChart();

  @override
  Widget build(BuildContext context) => ReadingNotice(
    title: 'Chưa chọn lá số',
    message: 'Hãy mở một lá số trong Sổ Mệnh để xem luận giải.',
    action: 'Về Sổ Mệnh',
    onAction: () => context.go(AppRoute.horoscope),
  );
}

class _ChartUnavailable extends ConsumerWidget {
  const _ChartUnavailable();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(readingPageViewProvider.select((v) => v.error));
    return ReadingNotice(
      title: 'Chưa có dữ liệu lá số',
      message: error ?? 'Không tìm thấy dữ liệu chi tiết của lá số.',
      action: 'Về Sổ Mệnh',
      onAction: () => context.go(AppRoute.horoscope),
    );
  }
}
