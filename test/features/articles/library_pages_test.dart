import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/core/share/share_text.dart';
import 'package:tuvicuatoi/features/articles/data/article_repository.dart';
import 'package:tuvicuatoi/features/articles/domain/article_models.dart';
import 'package:tuvicuatoi/features/articles/presentation/article_detail_page.dart';
import 'package:tuvicuatoi/features/articles/presentation/articles_page.dart';
import 'package:tuvicuatoi/features/articles/presentation/providers/article_providers.dart';

Article _article(
  String slug,
  String title,
  String category, {
  bool featured = false,
  List<String>? content,
}) => Article(
  id: slug,
  slug: slug,
  title: title,
  category: category,
  summary: 'Tóm tắt của $title',
  content:
      content ?? ['# $title', '## Mở đầu', 'Nội dung **quan trọng** của bài.'],
  readTime: '5 phút đọc',
  publishDate: '04/12/2026',
  author: 'Tử Vi Học Viện',
  imageUrl: '',
  tags: [category],
  isFeatured: featured,
);

class _FakeRepo extends ArticleRepository {
  _FakeRepo() : super(Dio());

  final featured = _article(
    'nguon-goc-12-cung',
    'Nguồn gốc 12 cung Tử Vi',
    'Cổ Thư & Thuật Số',
    featured: true,
  );
  int catalogCalls = 0;
  final views = <String>[];

  @override
  Future<ArticleCatalog> getCatalog({CancelToken? cancelToken}) async {
    catalogCalls++;
    return ArticleCatalog(
      categories: const [
        'Tất cả',
        'Cổ Thư & Thuật Số',
        'Vận Hạn Năm',
        'Phong Thủy Ứng Dụng',
      ],
      featured: featured,
      articles: [
        featured,
        _article('van-han-2026', 'Vận hạn năm 2026 Bính Ngọ', 'Vận Hạn Năm'),
        _article('luu-nien', 'Lưu niên và tiểu hạn', 'Vận Hạn Năm'),
        _article('nhat-van', 'Nhật vận và nhịp nghỉ', 'Vận Hạn Năm'),
        _article(
          'phong-thuy-1',
          'Phong thủy không gian sống',
          'Phong Thủy Ứng Dụng',
        ),
      ],
    );
  }

  @override
  Future<void> recordPageView(String path, {CancelToken? cancelToken}) async {
    views.add(path);
  }
}

Future<void> _pump(
  WidgetTester tester,
  _FakeRepo repo, {
  String initial = '/',
  List<Override> extra = const [],
}) async {
  tester.view.physicalSize = const Size(390 * 2, 1700 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const ArticlesPage()),
      GoRoute(path: '/other', builder: (_, _) => const Text('TRANG KHÁC')),
      GoRoute(
        path: '/articles/:slug',
        builder: (_, state) =>
            ArticleDetailPage(slug: state.pathParameters['slug']!),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [articleRepositoryProvider.overrideWithValue(repo), ...extra],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> _unmount(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox());

void main() {
  group('SH-10 danh sách', () {
    testWidgets('chip chuyên mục, bài nổi bật và danh sách lấy từ máy chủ', (
      tester,
    ) async {
      await _pump(tester, _FakeRepo());

      expect(find.text('Thư Viện Cổ Thư'), findsOneWidget);
      expect(find.text('Tất cả'), findsOneWidget);
      expect(find.text('Cổ Thư & Thuật Số'), findsWidgets);
      expect(find.text('Vận Hạn Năm'), findsWidgets);
      expect(find.text('BÀI ĐỌC NỔI BẬT'), findsOneWidget);
      expect(find.text('Nguồn gốc 12 cung Tử Vi'), findsOneWidget);
      expect(find.text('Đọc cổ thư ngay'), findsOneWidget);
      expect(find.text('CẨM NANG TUYỂN CHỌN'), findsOneWidget);
      expect(find.text('Lưu niên và tiểu hạn'), findsOneWidget);
      // Bài nổi bật không lặp lại trong danh sách.
      expect(find.text('Nguồn gốc 12 cung Tử Vi'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('chọn chuyên mục lọc danh sách và ẩn bài nổi bật', (
      tester,
    ) async {
      await _pump(tester, _FakeRepo());

      // Hàng chip cuộn ngang: kéo để lộ chip thứ ba rồi chọn.
      await tester.drag(find.text('Tất cả'), const Offset(-300, 0));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Vận Hạn Năm').first);
      await tester.pump();

      expect(find.text('KẾT QUẢ (3)'), findsOneWidget);
      expect(find.text('Lưu niên và tiểu hạn'), findsOneWidget);
      expect(find.text('Phong thủy không gian sống'), findsNothing);
      expect(find.text('BÀI ĐỌC NỔI BẬT'), findsNothing);
      await _unmount(tester);
    });

    testWidgets('tìm không dấu, và báo khi không có kết quả', (tester) async {
      await _pump(tester, _FakeRepo());

      await tester.enterText(find.byType(TextField), 'luu nien');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('KẾT QUẢ (1)'), findsOneWidget);
      expect(find.text('Lưu niên và tiểu hạn'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Không tìm thấy bài viết phù hợp.'), findsOneWidget);

      await tester.tap(find.byTooltip('Xoá từ khoá'));
      await tester.pump();
      expect(find.text('CẨM NANG TUYỂN CHỌN'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('chạm bài mở màn chi tiết', (tester) async {
      await _pump(tester, _FakeRepo());

      await tester.tap(find.text('Lưu niên và tiểu hạn'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }

      expect(find.text('Bài Đọc Cổ Thư'), findsOneWidget);
      await _unmount(tester);
    });
  });

  group('SH-11 chi tiết', () {
    testWidgets('hiện đầu bài, nội dung, ghi lượt xem và bài liên quan', (
      tester,
    ) async {
      final repo = _FakeRepo();
      await _pump(tester, repo, initial: '/articles/van-han-2026');

      expect(find.text('Bài Đọc Cổ Thư'), findsOneWidget);
      expect(find.text('Vận hạn năm 2026 Bính Ngọ'), findsOneWidget);
      expect(find.text('VẬN HẠN NĂM · 5 PHÚT ĐỌC'), findsOneWidget);
      expect(find.text('04/12/2026'), findsOneWidget);
      expect(find.text('Tác giả: Tử Vi Học Viện'), findsOneWidget);
      expect(
        find.text('Tóm tắt của Vận hạn năm 2026 Bính Ngọ'),
        findsOneWidget,
      );
      expect(find.text('Mở đầu'), findsOneWidget);
      expect(
        find.textContaining('Nội dung quan trọng của bài.', findRichText: true),
        findsOneWidget,
      );
      expect(repo.views, ['/articles/van-han-2026']);

      await tester.scrollUntilVisible(
        find.text('BÀI VIẾT LIÊN QUAN'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Lưu niên và tiểu hạn'), findsOneWidget);
      expect(find.text('Nhật vận và nhịp nghỉ'), findsOneWidget);
      // Chỉ còn tiêu đề ở đầu bài: bài đang đọc không lặp trong bài liên quan.
      expect(find.text('Vận hạn năm 2026 Bính Ngọ'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('nút Aa đổi giữa Giấy dó và Giấy ngà', (tester) async {
      await _pump(tester, _FakeRepo(), initial: '/articles/luu-nien');
      expect(find.text('Aa Giấy dó'), findsOneWidget);

      await tester.tap(find.text('Aa Giấy dó'));
      await tester.pump();
      expect(find.text('Aa Giấy ngà'), findsOneWidget);

      await tester.tap(find.text('Aa Giấy ngà'));
      await tester.pump();
      expect(find.text('Aa Giấy dó'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('Chia Sẻ Bài gửi tiêu đề, tóm tắt và liên kết bài', (
      tester,
    ) async {
      String? shared;
      await _pump(
        tester,
        _FakeRepo(),
        initial: '/articles/luu-nien',
        extra: [
          shareTextProvider.overrideWithValue((text) async => shared = text),
        ],
      );

      await tester.scrollUntilVisible(
        find.text('Chia Sẻ Bài'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Chia Sẻ Bài'));
      await tester.pump();

      expect(shared, contains('Lưu niên và tiểu hạn'));
      expect(shared, contains('Tóm tắt của Lưu niên và tiểu hạn'));
      expect(shared, endsWith('/articles/luu-nien'));
      await _unmount(tester);
    });

    testWidgets('slug không có trong danh sách báo không tìm thấy', (
      tester,
    ) async {
      await _pump(tester, _FakeRepo(), initial: '/articles/khong-co');

      expect(find.text('Không tìm thấy bài viết này.'), findsOneWidget);
      await _unmount(tester);
    });
  });

  group('hiệu năng và state', () {
    testWidgets('gõ tìm kiếm chưa dựng lại hàng chip hay danh sách', (
      tester,
    ) async {
      await _pump(tester, _FakeRepo());
      final rebuilt = <String>{};
      debugOnRebuildDirtyWidget = (element, builtOnce) =>
          rebuilt.add(element.widget.runtimeType.toString());
      addTearDown(() => debugOnRebuildDirtyWidget = null);

      await tester.enterText(find.byType(TextField), 'luu');
      await tester.pump(const Duration(milliseconds: 100)); // trước khi lọc
      debugOnRebuildDirtyWidget = null;

      expect(
        rebuilt.intersection({
          'LibraryCategoryChips',
          'LibraryArticleRow',
          'LibraryFeaturedCard',
          '_LibraryBody',
        }),
        isEmpty,
        reason: 'dựng lại thừa: $rebuilt',
      );
      await tester.pump(const Duration(milliseconds: 300));
      await _unmount(tester);
    });

    testWidgets('đổi chuyên mục không dựng lại ô tìm kiếm', (tester) async {
      await _pump(tester, _FakeRepo());
      final rebuilt = <String>{};
      debugOnRebuildDirtyWidget = (element, builtOnce) =>
          rebuilt.add(element.widget.runtimeType.toString());
      addTearDown(() => debugOnRebuildDirtyWidget = null);

      await tester.tap(find.text('Cổ Thư & Thuật Số').first);
      await tester.pump();
      debugOnRebuildDirtyWidget = null;

      expect(rebuilt, contains('_LibraryBody'));
      expect(rebuilt.contains('HeritageSearchField'), isFalse);
      await _unmount(tester);
    });

    testWidgets('cuộn và đổi nền giấy chỉ dựng lại phần cần thiết', (
      tester,
    ) async {
      await _pump(tester, _FakeRepo(), initial: '/articles/van-han-2026');
      final rebuilt = <String>{};
      debugOnRebuildDirtyWidget = (element, builtOnce) =>
          rebuilt.add(element.widget.runtimeType.toString());
      addTearDown(() => debugOnRebuildDirtyWidget = null);

      // Cuộn không dựng lại widget nào ngoài các khối mới lộ ra.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -120));
      await tester.pump();
      expect(
        rebuilt.intersection({'_ArticleSheet', '_Related', 'ArticleSheetHead'}),
        isEmpty,
        reason: 'cuộn dựng lại thừa: $rebuilt',
      );

      rebuilt.clear();
      await tester.tap(find.text('Aa Giấy dó'));
      await tester.pump();
      debugOnRebuildDirtyWidget = null;
      expect(
        rebuilt.intersection({
          '_ArticleSheet',
          '_Related',
          'LibraryArticleRow',
        }),
        isEmpty,
        reason: 'đổi giấy dựng lại thừa: $rebuilt',
      );
      await _unmount(tester);
    });

    testWidgets(
      'bộ lọc giữ khi đọc bài rồi quay lại, và xoá khi rời thư viện',
      (tester) async {
        await _pump(tester, _FakeRepo());
        final router = GoRouter.of(tester.element(find.byType(ArticlesPage)));

        await tester.tap(find.text('Cổ Thư & Thuật Số').first);
        await tester.pump();
        expect(find.text('KẾT QUẢ (1)'), findsOneWidget);

        unawaited(router.push('/articles/luu-nien'));
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 60));
        }
        router.pop();
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 60));
        }
        expect(find.text('KẾT QUẢ (1)'), findsOneWidget, reason: 'còn lọc');

        router.go('/other');
        await tester.pump();
        await tester.pump(const Duration(seconds: 1)); // hết chuyển trang
        router.go('/');
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('CẨM NANG TUYỂN CHỌN'), findsOneWidget);
        await _unmount(tester);
      },
    );
  });

  test('relatedArticles ưu tiên cùng chuyên mục và không lặp bài hiện tại', () {
    final a = _article('a', 'A', 'X');
    final b = _article('b', 'B', 'Y');
    final c = _article('c', 'C', 'X');
    final d = _article('d', 'D', 'X');

    expect(relatedArticles([a, b, c, d], a).map((e) => e.slug), ['c', 'd']);
    expect(relatedArticles([a, b, c], c).map((e) => e.slug), ['a', 'b']);
    expect(relatedArticles([a], a), isEmpty);
  });
}
