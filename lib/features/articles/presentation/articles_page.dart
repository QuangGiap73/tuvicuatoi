import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/theme/heritage_tokens.dart';
import '../../../core/widgets/heritage/heritage_background.dart';
import '../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../core/widgets/heritage/heritage_frame.dart';
import '../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../core/widgets/heritage/heritage_search_field.dart';
import 'providers/article_providers.dart';
import 'widgets/library_article_row.dart';
import 'widgets/library_category_chips.dart';
import 'widgets/library_featured_card.dart';

/// SH-10 Thư Viện Cổ Thư & Cẩm Nang. Toàn bộ dữ liệu (chuyên mục, bài nổi bật,
/// danh sách) lấy từ `GET /api/articles/`; tìm kiếm và lọc chạy ngay trên máy.
class ArticlesPage extends ConsumerStatefulWidget {
  const ArticlesPage({this.missionCode, super.key});

  /// Nhiệm vụ "Đọc bài": được chuyển tiếp sang màn bài để ghi nhận khi đọc.
  final String? missionCode;

  @override
  ConsumerState<ArticlesPage> createState() => _ArticlesPageState();
}

class _ArticlesPageState extends ConsumerState<ArticlesPage> {
  static const _debounce = Duration(milliseconds: 250);

  late final TextEditingController _search;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(
      text: ref.read(articleFilterControllerProvider).query,
    );
    Future.microtask(ref.read(articleCatalogControllerProvider.notifier).load);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    _timer?.cancel();
    _timer = Timer(_debounce, () {
      if (mounted) {
        ref.read(articleFilterControllerProvider.notifier).setQuery(value);
      }
    });
  }

  void _clearSearch() {
    _timer?.cancel();
    ref.read(articleFilterControllerProvider.notifier).setQuery('');
  }

  void _open(String slug) {
    final code = widget.missionCode?.trim();
    final query = code == null || code.isEmpty
        ? ''
        : '?missionCode=${Uri.encodeQueryComponent(code)}';
    context.push('${AppRoute.articles}/${Uri.encodeComponent(slug)}$query');
  }

  @override
  Widget build(BuildContext context) => HeritageScaffold(
    title: 'Thư Viện Cổ Thư',
    onBack: () => context.canPop() ? context.pop() : context.go(AppRoute.home),
    body: RefreshIndicator(
      color: HeritageColors.crimson,
      onRefresh: () =>
          ref.read(articleCatalogControllerProvider.notifier).load(force: true),
      child: CustomScrollView(
        key: const PageStorageKey('articles-scroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            sliver: SliverToBoxAdapter(
              child: RepaintBoundary(
                child: HeritageSearchField(
                  controller: _search,
                  hint: 'Tìm bài viết cổ thư, tử vi, phong thủy...',
                  onChanged: _onSearch,
                  onCleared: _clearSearch,
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: LibraryCategoryChips()),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          _LibraryBody(onOpen: _open),
        ],
      ),
    ),
  );
}

/// Đang tải / lỗi / danh sách. Chỉ phần này theo dõi catalog và bộ lọc.
class _LibraryBody extends ConsumerWidget {
  const _LibraryBody({required this.onOpen});

  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(
      articleCatalogControllerProvider.select(
        (s) =>
            (loaded: s.catalog != null, loading: s.isLoading, error: s.error),
      ),
    );
    if (!status.loaded) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: status.error != null && !status.loading
            ? _Notice(
                message: status.error!,
                action: 'Thử lại',
                onAction: () => ref
                    .read(articleCatalogControllerProvider.notifier)
                    .load(force: true),
              )
            : const Center(
                child: CircularProgressIndicator(color: HeritageColors.crimson),
              ),
      );
    }
    final view = ref.watch(articleLibraryViewProvider);
    final bottom = MediaQuery.paddingOf(context).bottom + 28;
    final featured = view.featured;
    final count = view.items.length;
    final empty = view.items.isEmpty && featured == null;
    return SliverMainAxisGroup(
      slivers: [
        if (featured != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 22),
            sliver: SliverToBoxAdapter(
              child: LibraryFeaturedCard(
                article: featured,
                onTap: () => onOpen(featured.slug),
              ),
            ),
          ),
        if (!empty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Center(
                child: HeritageSectionTitle(
                  view.filtering ? 'KẾT QUẢ ($count)' : 'CẨM NANG TUYỂN CHỌN',
                ),
              ),
            ),
          ),
        if (empty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _Notice(message: 'Không tìm thấy bài viết phù hợp.'),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(14, 0, 14, bottom),
            sliver: SliverList.separated(
              itemCount: count,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, index) {
                final article = view.items[index];
                return LibraryArticleRow(
                  article: article,
                  onTap: () => onOpen(article.slug),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message, this.action, this.onAction});

  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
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
              message,
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 12,
                weight: 400,
                color: HeritageColors.inkMuted,
                height: 1.5,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 14),
              HeritageCapsButton(label: action!, onPressed: onAction),
            ],
          ],
        ),
      ),
    ),
  );
}
