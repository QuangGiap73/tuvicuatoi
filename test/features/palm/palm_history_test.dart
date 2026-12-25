import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/palm/data/palm_repository.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_error.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_history_format.dart';
import 'package:tuvicuatoi/features/palm/presentation/pages/palm_history_page.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_history_provider.dart';
import 'package:tuvicuatoi/features/palm/state/palm_history_state.dart';

import 'palm_fakes.dart';

void main() {
  group('định dạng & tìm kiếm', () {
    test('tên, tay, ngày hiển thị', () {
      final scan = palmSummary('a', title: '  ');
      expect(palmScanTitle(scan), 'Bản Luận Giải Chỉ Tay');
      expect(palmScanHandLabel(scan), 'Tay trái · Tiên Thiên');
      expect(
        palmScanHandLabel(palmSummary('b', hand: 'right')),
        'Tay phải · Hậu Thiên',
      );
      expect(
        palmScanDateLabel(scan),
        matches(r'^\d{2}/\d{2}/2026 · \d{2}:\d{2}$'),
      );
    });

    test('dòng phụ chỉ có tay và ngày, không có giờ', () {
      expect(
        palmScanSubtitle(palmSummary('a')),
        matches(r'^Tay trái · Tiên Thiên · \d{2}/\d{2}/2026$'),
      );
    });

    test('tìm theo tên và theo tay, không phân biệt hoa thường', () {
      final scans = [
        palmSummary('a', title: 'Tay của Mẹ'),
        palmSummary('b', title: 'Của tôi', hand: 'right'),
      ];
      expect(searchPalmScans(scans, 'MẸ').map((s) => s.scanId), ['a']);
      expect(searchPalmScans(scans, 'tay phải').map((s) => s.scanId), ['b']);
      expect(searchPalmScans(scans, ''), scans);
      expect(searchPalmScans(scans, 'zzz'), isEmpty);
    });
  });

  group('PalmHistoryController', () {
    late FakePalmRepository repo;

    ProviderContainer make({bool signedIn = true}) {
      final c = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(
            () => FakePalmAuth(signedIn ? palmTestUser : null),
          ),
          palmRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    Future<PalmHistoryState> loaded(ProviderContainer c) async {
      await c.read(authControllerProvider.future);
      final sub = c.listen(palmHistoryProvider, (_, _) {});
      addTearDown(sub.close);
      // Cho microtask tự tải và lời gọi giả hoàn tất.
      for (var i = 0; i < 6; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      return c.read(palmHistoryProvider);
    }

    setUp(() {
      repo = FakePalmRepository()
        ..historyItems = [
          for (var i = 0; i < 45; i++) palmSummary('s$i', title: 'Quét $i'),
        ];
    });

    test('đăng nhập: tự tải trang đầu, còn nữa thì tải thêm', () async {
      final c = make();
      final state = await loaded(c);
      expect(state.isLoaded, isTrue);
      expect(state.items.length, palmHistoryPageSize);
      expect(state.total, 45);
      expect(state.hasMore, isTrue);

      final notifier = c.read(palmHistoryProvider.notifier);
      await notifier.loadMore();
      await notifier.loadMore();
      expect(c.read(palmHistoryProvider).items.length, 45);
      expect(c.read(palmHistoryProvider).hasMore, isFalse);
      // Hết rồi thì không gọi nữa.
      final before = repo.historyCalls;
      await notifier.loadMore();
      expect(repo.historyCalls, before);
    });

    test('khách: không gọi máy chủ', () async {
      final c = make(signedIn: false);
      final state = await loaded(c);
      expect(state.phase, PalmHistoryPhase.idle);
      expect(repo.historyCalls, 0);
    });

    test('tải lỗi lần đầu: báo lỗi, tải lại được', () async {
      repo.failures['history'] = [PalmException.of(PalmErrorKind.offline)];
      final c = make();
      final state = await loaded(c);
      expect(state.hasError, isTrue);
      expect(
        state.errorMessage,
        PalmException.of(PalmErrorKind.offline).message,
      );
      await c.read(palmHistoryProvider.notifier).load();
      expect(c.read(palmHistoryProvider).isLoaded, isTrue);
    });

    test('làm mới lỗi khi đã có dữ liệu: giữ nguyên danh sách', () async {
      final c = make();
      await loaded(c);
      repo.failures['history'] = [PalmException.of(PalmErrorKind.offline)];
      await c.read(palmHistoryProvider.notifier).load();
      final state = c.read(palmHistoryProvider);
      expect(state.isLoaded, isTrue);
      expect(state.items, isNotEmpty);
      expect(state.errorMessage, isNotNull);
    });

    test('đổi tên: cập nhật đúng thẻ; tên rỗng bị từ chối', () async {
      final c = make();
      await loaded(c);
      final notifier = c.read(palmHistoryProvider.notifier);
      await notifier.rename('s1', '  Tay mới  ');
      final item = c
          .read(palmHistoryProvider)
          .items
          .firstWhere((s) => s.scanId == 's1');
      expect(item.title, 'Tay mới');
      await expectLater(
        notifier.rename('s1', '   '),
        throwsA(isA<PalmException>()),
      );
      expect(repo.calls.where((x) => x == 'rename').length, 1);
    });

    test('đổi tên lỗi: tên cũ còn nguyên, hết trạng thái bận', () async {
      final c = make();
      await loaded(c);
      repo.failures['rename'] = [PalmException.of(PalmErrorKind.offline)];
      final notifier = c.read(palmHistoryProvider.notifier);
      await expectLater(
        notifier.rename('s1', 'Tên khác'),
        throwsA(isA<PalmException>()),
      );
      final state = c.read(palmHistoryProvider);
      expect(state.items.firstWhere((s) => s.scanId == 's1').title, 'Quét 1');
      expect(state.busyIds, isEmpty);
    });

    test('xóa một lần quét: gọi máy chủ rồi bỏ khỏi danh sách', () async {
      final c = make();
      await loaded(c);
      await c.read(palmHistoryProvider.notifier).remove('s0');
      final state = c.read(palmHistoryProvider);
      expect(repo.deleted, ['s0']);
      expect(state.items.any((s) => s.scanId == 's0'), isFalse);
      expect(state.total, 44);
    });

    test('xóa lỗi: danh sách giữ nguyên', () async {
      final c = make();
      await loaded(c);
      repo.failures['delete'] = [PalmException.of(PalmErrorKind.offline)];
      await expectLater(
        c.read(palmHistoryProvider.notifier).remove('s0'),
        throwsA(isA<PalmException>()),
      );
      final state = c.read(palmHistoryProvider);
      expect(state.items.any((s) => s.scanId == 's0'), isTrue);
      expect(state.busyIds, isEmpty);
    });

    test('removeLocal: bỏ khỏi danh sách mà không gọi máy chủ', () async {
      final c = make();
      await loaded(c);
      c.read(palmHistoryProvider.notifier).removeLocal('s3');
      final state = c.read(palmHistoryProvider);
      expect(state.items.any((s) => s.scanId == 's3'), isFalse);
      expect(state.total, 44);
      expect(repo.deleted, isEmpty);
    });

    test('xóa toàn bộ: danh sách rỗng, trả số đã xóa', () async {
      final c = make();
      await loaded(c);
      final count = await c.read(palmHistoryProvider.notifier).removeAll();
      expect(count, 45);
      final state = c.read(palmHistoryProvider);
      expect(state.items, isEmpty);
      expect(state.isLoaded, isTrue);
    });
  });

  group('PalmHistoryPage', () {
    late FakePalmRepository repo;
    late GoRouter router;

    Future<void> pumpPage(
      WidgetTester tester, {
      Size size = const Size(390, 844),
      int count = 3,
    }) async {
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.runAsync(HeritageArt.preload);
      repo = FakePalmRepository()
        ..historyItems = [
          for (var i = 0; i < count; i++)
            palmSummary(
              'p$i',
              title: 'Lần quét $i',
              hasReading: i != 1,
              unlockedFull: i == 2,
            ),
        ];
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
          palmRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);
      await tester.runAsync(
        () => container.read(authControllerProvider.future),
      );
      router = GoRouter(
        initialLocation: AppRoute.palm,
        routes: [
          GoRoute(
            path: AppRoute.palm,
            builder: (_, _) => const Scaffold(body: Text('trang đầu')),
            routes: [
              GoRoute(
                path: 'history',
                builder: (_, _) => const PalmHistoryPage(),
              ),
              GoRoute(
                path: 'result/:scanId',
                builder: (_, s) => Scaffold(
                  body: Text('kết quả ${s.pathParameters['scanId']}'),
                ),
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump();
      router.push(AppRoute.palmHistory);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('hiện số lần quét, tên, tay và nhãn trạng thái', (
      tester,
    ) async {
      await pumpPage(tester);
      expect(find.text('Kết Quả Cũ'), findsOneWidget);
      expect(find.text('3 lần quét'), findsOneWidget);
      expect(find.text('Lần quét 0'), findsOneWidget);
      expect(find.textContaining('Tay trái · Tiên Thiên'), findsWidgets);
      expect(find.text('Chưa có luận giải'), findsOneWidget);
      expect(find.text('Đã mở đủ 16 hồi'), findsOneWidget);
      expect(find.text('Mở một phần'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('chưa có lần quét nào: mời quét, bấm về trang đầu', (
      tester,
    ) async {
      await pumpPage(tester, count: 0);
      expect(find.text('Chưa có lần quét nào'), findsOneWidget);
      await tester.tap(find.text('Quét tay ngay'));
      await tester.pumpAndSettle();
      expect(find.text('trang đầu'), findsOneWidget);
    });

    testWidgets('bấm một thẻ mở kết quả của lần quét đó', (tester) async {
      await pumpPage(tester);
      await tester.tap(find.text('Lần quét 0'));
      await tester.pumpAndSettle();
      expect(find.text('kết quả p0'), findsOneWidget);
    });

    testWidgets('lần quét dở dang: báo rõ, cho xóa, không mở kết quả', (
      tester,
    ) async {
      await pumpPage(tester);
      await tester.tap(find.text('Lần quét 1'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Chưa có luận giải'), findsWidgets);
      expect(find.text('Xóa lần quét'), findsOneWidget);
      expect(find.textContaining('kết quả p1'), findsNothing);

      await tester.tap(find.text('Xóa lần quét'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(repo.deleted, ['p1']);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Lần quét 1'), findsNothing);
      expect(find.text('2 lần quét'), findsOneWidget);
    });

    testWidgets('menu "⋯": đổi tên', (tester) async {
      await pumpPage(tester);
      await tester.tap(find.byTooltip('Thao tác').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Đổi tên'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Đổi tên lần quét'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Tay của Mẹ');
      await tester.tap(find.text('Lưu tên'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(repo.calls, contains('rename'));
      expect(find.text('Tay của Mẹ'), findsOneWidget);
      expect(find.text('Lần quét 0'), findsNothing);
    });

    testWidgets('đổi tên: tên rỗng bị chặn ngay trong bảng', (tester) async {
      await pumpPage(tester);
      await tester.tap(find.byTooltip('Thao tác').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Đổi tên'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.enterText(find.byType(TextField), '   ');
      await tester.tap(find.text('Lưu tên'));
      await tester.pump();
      expect(find.text('Hãy nhập tên cho lần quét.'), findsOneWidget);
      expect(repo.calls, isNot(contains('rename')));
    });

    testWidgets('xóa: hỏi xác nhận nêu rõ cả ảnh lẫn luận giải', (
      tester,
    ) async {
      await pumpPage(tester);
      await tester.tap(find.byTooltip('Thao tác').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Xóa ảnh và kết quả'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Xóa ảnh và kết quả?'), findsOneWidget);
      expect(find.textContaining('luận giải 16 hồi'), findsOneWidget);
      expect(repo.deleted, isEmpty);

      await tester.tap(find.text('Giữ lại'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(repo.deleted, isEmpty);

      await tester.tap(find.byTooltip('Thao tác').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Xóa ảnh và kết quả'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Xóa vĩnh viễn'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(repo.deleted, ['p0']);
      expect(find.text('Lần quét 0'), findsNothing);
    });

    testWidgets('xóa toàn bộ: xác nhận rồi hiện trạng thái rỗng', (
      tester,
    ) async {
      await pumpPage(tester);
      await tester.ensureVisible(find.text('Xóa toàn bộ lịch sử NĐ13'));
      await tester.pump();
      await tester.tap(find.text('Xóa toàn bộ lịch sử NĐ13'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Xóa toàn bộ lịch sử?'), findsOneWidget);
      await tester.tap(find.text('Xóa tất cả'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(repo.calls, contains('deleteAll'));
      expect(find.text('Chưa có lần quét nào'), findsOneWidget);
    });

    testWidgets('cuộn gần cuối thì tải thêm trang kế tiếp', (tester) async {
      await pumpPage(tester, count: 45);
      expect(repo.historyCalls, 1);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -6000));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(repo.historyCalls, greaterThan(1));
    });

    testWidgets('không tràn ở màn hẹp 288dp', (tester) async {
      await pumpPage(tester, size: const Size(288, 600));
      expect(tester.takeException(), isNull);
    });
  });
}
