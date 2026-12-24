import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/share/share_text.dart';
import '../../../core/theme/heritage_tokens.dart';
import '../../../core/widgets/heritage/heritage_background.dart';
import '../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../core/widgets/heritage/heritage_frame.dart';
import '../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../core/widgets/heritage/heritage_snack.dart';
import '../../interpretation/presentation/widgets/reader/reader_progress_line.dart';
import '../../wallet/presentation/wallet_controller.dart';
import '../domain/article_models.dart';
import 'providers/article_providers.dart';
import 'widgets/article_sheet_parts.dart';
import 'widgets/library_article_row.dart';

/// SH-11 Chi tiết bài đọc cổ thư: tờ giấy dó (hoặc giấy ngà), vạch tiến độ,
/// chia sẻ và bài liên quan. Dữ liệu lấy từ danh sách `GET /api/articles/`
/// (máy chủ không có API chi tiết riêng cho từng bài).
class ArticleDetailPage extends ConsumerStatefulWidget {
  const ArticleDetailPage({required this.slug, this.missionCode, super.key});

  final String slug;
  final String? missionCode;

  @override
  ConsumerState<ArticleDetailPage> createState() => _ArticleDetailPageState();
}

class _ArticleDetailPageState extends ConsumerState<ArticleDetailPage> {
  bool _missionRecorded = false;

  /// Chỉ vạch tiến độ lắng nghe giá trị này, nên cuộn không dựng lại widget.
  final _progress = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    Future.microtask(_prepare);
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  Future<void> _prepare() async {
    await ref.read(articleCatalogControllerProvider.notifier).load();
    if (!mounted) return;
    final article = ref
        .read(articleCatalogControllerProvider)
        .catalog
        ?.findBySlug(widget.slug);
    if (article != null) {
      await ref
          .read(articleEngagementServiceProvider)
          .recordPageView('/articles/${article.slug}');
    }
    final missionCode = widget.missionCode?.trim() ?? '';
    if (article == null || missionCode.isEmpty || _missionRecorded) return;
    _missionRecorded = true;
    await ref
        .read(walletControllerProvider.notifier)
        .recordMissionActionByCode(missionCode);
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical ||
        notification is! ScrollUpdateNotification) {
      return false;
    }
    final max = notification.metrics.maxScrollExtent;
    final value = max <= 0
        ? 0.0
        : (notification.metrics.pixels / max).clamp(0.0, 1.0);
    if ((value - _progress.value).abs() > .003) _progress.value = value;
    return false;
  }

  Future<void> _share(Article article) async {
    final summary = article.summary.isEmpty ? '' : '\n\n${article.summary}';
    final link =
        '${AppConfig.siteUrl}/articles/${Uri.encodeComponent(article.slug)}';
    try {
      await ref.read(shareTextProvider)('${article.title}$summary\n\n$link');
    } catch (_) {
      if (mounted) showHeritageSnack(context, 'Không mở được bảng chia sẻ.');
    }
  }

  void _openRelated(Article article) =>
      context.push('${AppRoute.articles}/${Uri.encodeComponent(article.slug)}');

  @override
  Widget build(BuildContext context) {
    final article = ref.watch(articleBySlugProvider(widget.slug));
    return HeritageScaffold(
      title: 'Bài Đọc Cổ Thư',
      // Bài dài đọc liền mạch: không rắc cánh hoa rơi làm xao nhãng và tốn GPU.
      showPetals: false,
      trailingReserve: 132,
      onBack: () =>
          context.canPop() ? context.pop() : context.go(AppRoute.articles),
      trailing: article == null ? null : const _PaperToggle(),
      body: article == null
          ? _MissingArticle(slug: widget.slug)
          : Stack(
              children: [
                NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: CustomScrollView(
                    key: PageStorageKey('article-${article.slug}'),
                    slivers: [
                      const SliverToBoxAdapter(child: SizedBox(height: 14)),
                      _ArticleSheet(
                        article: article,
                        onShare: () => _share(article),
                      ),
                      _Related(slug: article.slug, onOpen: _openRelated),
                    ],
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: ReaderProgressLine(
                    progress: _progress,
                    trackColor: const Color(0x1F7D1E16),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Nút "Aa Giấy dó" ↔ "Aa Giấy ngà".
class _PaperToggle extends ConsumerWidget {
  const _PaperToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paper = ref.watch(articlePaperProvider);
    return HeritageCapsButton(
      label: 'Aa ${paper.label}',
      tone: HeritageTone.gold,
      size: HeritageCapsSize.pill,
      fontSize: 11,
      horizontalPadding: 14,
      onPressed: () => ref.read(articlePaperProvider.notifier).toggle(),
    );
  }
}

/// Tờ giấy bài đọc: đầu + các khối thân bài (dựng dần theo cuộn) + cuối.
class _ArticleSheet extends ConsumerWidget {
  const _ArticleSheet({required this.article, required this.onShare});

  final Article article;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blocks = ref.watch(articleBlocksProvider(article.slug));
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: RepaintBoundary(child: ArticleSheetHead(article: article)),
          ),
          SliverList.builder(
            itemCount: blocks.length,
            itemBuilder: (_, index) =>
                RepaintBoundary(child: ArticleBlockTile(block: blocks[index])),
          ),
          SliverToBoxAdapter(
            child: RepaintBoundary(
              child: ArticleSheetFoot(article: article, onShare: onShare),
            ),
          ),
        ],
      ),
    );
  }
}

class _Related extends ConsumerWidget {
  const _Related({required this.slug, required this.onOpen});

  final String slug;
  final ValueChanged<Article> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final related = ref.watch(relatedArticlesProvider(slug));
    final bottom = MediaQuery.paddingOf(context).bottom + 28;
    if (related.isEmpty) {
      return SliverToBoxAdapter(child: SizedBox(height: bottom));
    }
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(14, 26, 14, bottom),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          const Center(child: HeritageSectionTitle('BÀI VIẾT LIÊN QUAN')),
          const SizedBox(height: 14),
          for (final article in related) ...[
            LibraryArticleRow(article: article, onTap: () => onOpen(article)),
            const SizedBox(height: 12),
          ],
        ]),
      ),
    );
  }
}

class _MissingArticle extends ConsumerWidget {
  const _MissingArticle({required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(
      articleCatalogControllerProvider.select(
        (s) => (loading: s.isLoading, error: s.error),
      ),
    );
    if (status.loading) {
      return const Center(
        child: CircularProgressIndicator(color: HeritageColors.crimson),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: HeritageFrame(
          fillWidth: true,
          shadow: false,
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                status.error ?? 'Không tìm thấy bài viết này.',
                textAlign: TextAlign.center,
                style: HeritageText.sans(
                  size: 12,
                  weight: 400,
                  color: HeritageColors.inkMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              HeritageCapsButton(
                label: 'Thử lại',
                onPressed: () => ref
                    .read(articleCatalogControllerProvider.notifier)
                    .load(force: true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
