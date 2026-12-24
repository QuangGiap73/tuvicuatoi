import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/text/vietnamese_fold.dart';
import '../../application/article_engagement_service.dart';
import '../../data/article_repository.dart';
import '../../domain/article_blocks.dart';
import '../../domain/article_models.dart';
import '../controllers/article_catalog_controller.dart';
import '../controllers/article_filter_controller.dart';
import '../state/article_catalog_state.dart';
import '../state/article_filter_state.dart';
import '../state/article_paper.dart';

final articleCatalogControllerProvider =
    NotifierProvider<ArticleCatalogController, ArticleCatalogState>(
      ArticleCatalogController.new,
    );

final articleEngagementServiceProvider = Provider<ArticleEngagementService>(
  (ref) => ArticleEngagementService(ref.watch(articleRepositoryProvider)),
);

/// Bộ lọc chỉ sống khi thư viện còn mở (kể cả lúc đang đọc một bài đẩy lên
/// trên). Thoát khỏi thư viện thì lần sau vào lại bắt đầu từ "Tất cả".
final articleFilterControllerProvider =
    NotifierProvider.autoDispose<ArticleFilterController, ArticleFilterState>(
      ArticleFilterController.new,
    );

final filteredArticlesProvider = Provider.autoDispose<List<Article>>((ref) {
  final articles = ref.watch(
    articleCatalogControllerProvider.select(
      (state) => state.catalog?.articles ?? const <Article>[],
    ),
  );
  final filter = ref.watch(articleFilterControllerProvider);
  return filterArticles(articles, filter);
});

/// Khoá tìm kiếm không dấu của từng bài, tính một lần rồi nhớ lại.
final _searchKeys = Expando<String>('articleSearchKey');

String _searchKey(Article article) => _searchKeys[article] ??= foldVietnamese(
  [article.title, article.summary, article.category, ...article.tags].join(' '),
);

/// Lọc theo chuyên mục (khớp đúng tên) và từ khoá (không phân biệt hoa/thường
/// và dấu tiếng Việt: "tu vi" tìm được "Tử Vi").
List<Article> filterArticles(
  List<Article> articles,
  ArticleFilterState filter,
) {
  final category = filter.category.trim().toLowerCase();
  final query = foldVietnamese(filter.query.trim());
  if ((category.isEmpty || category == 'tất cả') && query.isEmpty) {
    return articles;
  }
  return List.unmodifiable(
    articles.where((article) {
      final matchesCategory =
          category.isEmpty ||
          category == 'tất cả' ||
          article.category.toLowerCase() == category;
      if (!matchesCategory) return false;
      return query.isEmpty || _searchKey(article).contains(query);
    }),
  );
}

final articleBySlugProvider = Provider.family<Article?, String>((ref, slug) {
  return ref
      .watch(articleCatalogControllerProvider.select((state) => state.catalog))
      ?.findBySlug(slug);
});

/// Nền giấy đang chọn ở màn đọc bài; giữ khi mở bài khác trong phiên.
class ArticlePaperController extends Notifier<ArticlePaper> {
  @override
  ArticlePaper build() => ArticlePaper.giayDo;

  void toggle() => state = state.other;
}

final articlePaperProvider =
    NotifierProvider<ArticlePaperController, ArticlePaper>(
      ArticlePaperController.new,
    );

/// Bố cục màn danh sách: bài nổi bật (chỉ khi chưa lọc) và các bài còn lại.
class ArticleLibraryView {
  const ArticleLibraryView({
    required this.featured,
    required this.items,
    required this.filtering,
  });

  final Article? featured;
  final List<Article> items;
  final bool filtering;
}

final articleLibraryViewProvider = Provider.autoDispose<ArticleLibraryView>((
  ref,
) {
  final catalog = ref.watch(
    articleCatalogControllerProvider.select((state) => state.catalog),
  );
  final filter = ref.watch(articleFilterControllerProvider);
  final filtered = ref.watch(filteredArticlesProvider);
  final filtering = filter.query.isNotEmpty || filter.category != 'Tất cả';
  final featured = filtering ? null : catalog?.featured;
  final items = featured == null
      ? filtered
      : filtered.where((a) => a.slug != featured.slug).toList(growable: false);
  return ArticleLibraryView(
    featured: featured,
    items: items,
    filtering: filtering,
  );
});

/// Tối đa 2 bài liên quan: cùng chuyên mục trước, thiếu thì lấy bài mới nhất.
final relatedArticlesProvider = Provider.autoDispose
    .family<List<Article>, String>((ref, slug) {
      final catalog = ref.watch(
        articleCatalogControllerProvider.select((state) => state.catalog),
      );
      final current = catalog?.findBySlug(slug);
      if (catalog == null || current == null) return const [];
      return relatedArticles(catalog.articles, current);
    });

List<Article> relatedArticles(List<Article> articles, Article current) {
  final others = articles.where((a) => a.slug != current.slug);
  final same = others.where((a) => a.category == current.category);
  final rest = others.where((a) => a.category != current.category);
  return List.unmodifiable([...same, ...rest].take(2));
}

/// Các khối của bài đang đọc, tách một lần cho mỗi bài (không tách lại khi
/// đổi nền giấy hay cỡ chữ).
final articleBlocksProvider = Provider.autoDispose
    .family<List<ArticleBlock>, String>((ref, slug) {
      final article = ref.watch(articleBySlugProvider(slug));
      if (article == null) return const [];
      return parseArticleContent(article.content, title: article.title);
    });
