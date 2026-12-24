import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/router/protected_navigation.dart';
import '../../../core/settings/app_settings_controller.dart';
import '../../../core/widgets/heritage/heritage_snack.dart';
import 'controllers/interpretation_controller.dart';
import 'interpretation_actions.dart';
import 'providers/reader_providers.dart';
import 'providers/reading_catalog_providers.dart';
import 'state/reader_view.dart';
import 'widgets/catalog/reading_notice.dart';
import 'widgets/reader/reader_actions.dart';
import 'widgets/reader/reader_article_card.dart';
import 'widgets/reader/reader_mode_switch.dart';
import 'widgets/reader/reader_palette.dart';
import 'widgets/reader/reader_progress_line.dart';
import 'widgets/reader/reader_settings_sheet.dart';
import 'widgets/reader/reader_toolbar.dart';

/// TV-04 Màn đọc luận giải toàn trang: thanh công cụ tự ẩn khi cuộn xuống,
/// vạch tiến độ cuộn, bản Tinh Gọn ↔ Chuyên Sâu, cỡ chữ và nền Giấy/Đêm.
class ReadingPage extends ConsumerStatefulWidget {
  const ReadingPage({super.key});

  @override
  ConsumerState<ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends ConsumerState<ReadingPage> {
  static const _hideAfter = 80.0;

  final _scroll = ScrollController();

  /// Hai notifier này cập nhật theo cuộn nhưng chỉ vạch tiến độ và thanh công
  /// cụ lắng nghe, nên cuộn không dựng lại cả trang.
  final _progress = ValueNotifier<double>(0);
  final _toolbarVisible = ValueNotifier<bool>(true);

  @override
  void dispose() {
    _scroll.dispose();
    _progress.dispose();
    _toolbarVisible.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    final metrics = notification.metrics;
    if (notification is ScrollUpdateNotification) {
      final max = metrics.maxScrollExtent;
      final value = max <= 0 ? 0.0 : (metrics.pixels / max).clamp(0.0, 1.0);
      if ((value - _progress.value).abs() > .003) _progress.value = value;
      // Kéo nội dung lên (đọc xuống) thì ẩn thanh; kéo xuống (đọc lại) hoặc
      // về gần đầu bài thì hiện. `ValueNotifier` bỏ qua giá trị không đổi nên
      // chỉ lần đổi chiều mới làm thanh chuyển động.
      final delta = notification.scrollDelta ?? 0;
      if (metrics.pixels <= _hideAfter || delta < -2) {
        _toolbarVisible.value = true;
      } else if (delta > 2) {
        _toolbarVisible.value = false;
      }
    }
    return false;
  }

  void _resetPosition() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _progress.value = 0;
    _toolbarVisible.value = true;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(readerSectionKeyProvider, (previous, next) {
      if (previous != null && next != previous) _resetPosition();
    });
    final prefs = ref.watch(readerPrefsProvider);
    final palette = ReaderPalette.of(night: prefs.night);
    final view = ref.watch(readerViewProvider);
    final awaiting = ref.watch(readerAwaitingCatalogProvider);
    final padding = MediaQuery.paddingOf(context);
    final topInset = padding.top + ReaderToolbar.height + 2.5 + 12;

    return AnnotatedRegion(
      value: palette.overlay,
      child: Scaffold(
        backgroundColor: palette.backgroundBottom,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [palette.backgroundTop, palette.backgroundBottom],
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: CustomScrollView(
                    controller: _scroll,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          14,
                          topInset,
                          14,
                          padding.bottom + 32,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: view == null
                              ? (awaiting
                                    ? const ReadingNotice(
                                        title: 'Đang tải luận giải…',
                                        loading: true,
                                      )
                                    : const _NotFound())
                              : _Content(
                                  view: view,
                                  palette: palette,
                                  fontSize: prefs.fontSize,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: ValueListenableBuilder<bool>(
                  valueListenable: _toolbarVisible,
                  builder: (context, visible, child) => AnimatedSlide(
                    offset: visible ? Offset.zero : const Offset(0, -1),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    child: child,
                  ),
                  child: RepaintBoundary(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ReaderToolbar(
                          palette: palette,
                          title: view?.section.title ?? 'Luận giải',
                          onBack: () => context.canPop()
                              ? context.pop()
                              : context.go(AppRoute.interpretation),
                          onOpenSettings: () =>
                              showReaderSettingsSheet(context),
                          onListen: () =>
                              showComingSoon(context, 'Nghe đọc luận giải'),
                        ),
                        ReaderProgressLine(
                          progress: _progress,
                          trackColor: palette.night
                              ? const Color(0x33C9A35B)
                              : const Color(0x1F7D1E16),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Phần thân của trang: công tắc chế độ, thẻ bài, hành động. Tách riêng để
/// đổi cỡ chữ/nền không phải dựng lại thanh công cụ và ngược lại.
class _Content extends ConsumerWidget {
  const _Content({
    required this.view,
    required this.palette,
    required this.fontSize,
  });

  final ReaderView view;
  final ReaderPalette palette;
  final int fontSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final both = ref.watch(readingBuyOneGetBothProvider);
    final controller = ref.read(interpretationControllerProvider.notifier);
    final ready = view.phase == ReaderPhase.ready;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RepaintBoundary(child: ReaderModeSwitch(palette: palette)),
        const SizedBox(height: 14),
        ReaderArticleCard(
          view: view,
          palette: palette,
          fontSize: fontSize,
          buyOneGetBoth: both,
          onUnlock: () =>
              ReadingActions.unlockSection(context, ref, view.section),
          onRetry: () {
            if (view.phase == ReaderPhase.syncing) {
              controller.syncUnlockedContent(view.section);
            } else {
              controller.loadInterpretation(force: true);
            }
          },
        ),
        if (ready) ...[
          const SizedBox(height: 14),
          ReaderActionsBar(
            palette: palette,
            onRephrase: () => showComingSoon(context, 'Đổi góc diễn đạt'),
            onAskAi: () => openAiChat(
              context,
              ref,
              prompt:
                  'Hãy giải thích sâu hơn mục "${view.section.title}" '
                  'trong lá số của tôi.',
            ),
          ),
        ],
        if (view.previous != null || view.next != null) ...[
          const SizedBox(height: 14),
          ReaderNeighborBar(
            palette: palette,
            previous: view.previous,
            next: view.next,
            onSelect: ref.read(readerSectionKeyProvider.notifier).open,
          ),
        ],
        if (ready) ...[
          const SizedBox(height: 14),
          ReaderPalmPromo(onTap: () => showComingSoon(context, 'Xem chỉ tay')),
        ],
      ],
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) => ReadingNotice(
    title: 'Không tìm thấy mục luận giải',
    message: 'Hãy quay lại mục lục và chọn lại.',
    action: 'Về mục lục',
    onAction: () =>
        context.canPop() ? context.pop() : context.go(AppRoute.interpretation),
  );
}
