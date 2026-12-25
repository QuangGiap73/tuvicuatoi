import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/palm/data/palm_repository.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_analysis.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_enums.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_error.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_reading.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_result.dart';
import 'package:tuvicuatoi/features/palm/presentation/pages/palm_result_page.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_result_provider.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_result_ui_provider.dart';
import 'package:tuvicuatoi/features/palm/state/palm_result_ui_state.dart';

import 'palm_fakes.dart';

PalmResultData _data() => PalmResultData(
  scanId: 'scan-1',
  analysis: PalmAnalysis.fromJson(palmFixture('analyze_sample')),
  reading: PalmReading.fromJson(palmFixture('interpret_locked_sample')),
  hand: PalmHand.left,
  gender: PalmGender.male,
  roiImageUrl: 'https://example.invalid/roi.png',
);

void main() {
  group('PalmResultData', () {
    test('dựng 4 đường theo thứ tự Sinh · Trí · Tâm · Định Mệnh', () {
      final lines = _data().drawLines;
      expect(lines.map((l) => l.code), [
        PalmLineCode.life,
        PalmLineCode.head,
        PalmLineCode.heart,
        PalmLineCode.fate,
      ]);
      expect(lines.every((l) => l.points.length >= 2), isTrue);
    });

    test('lineAt chọn đúng đường khi chạm gần nét, null khi chạm xa', () {
      final data = _data();
      final line = data.drawLines.first;
      final onLine = line.points[line.points.length ~/ 2];
      expect(data.lineAt(onLine), line.code);
      expect(data.lineAt(const Offset(-500, -500)), isNull);
    });

    test('nhãn tay nêu rõ trái/phải và tiên/hậu thiên', () {
      expect(_data().handLabel, contains('trái'));
      expect(_data().handLabel, contains('Tiên Thiên'));
    });
  });

  group('PalmResultUi', () {
    test('đổi chủ đề đưa về hồi đầu, đổi hồi/đường/lớp độc lập', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final ui = c.read(palmResultUiProvider.notifier);
      final first = c.read(palmResultUiProvider).theme;
      ui.selectChapter(first, 2);
      expect(c.read(palmResultUiProvider).chapterOf(first), 2);
      ui.selectTheme(PalmThemeCode.career);
      expect(c.read(palmResultUiProvider).theme, PalmThemeCode.career);
      expect(c.read(palmResultUiProvider).chapterOf(PalmThemeCode.career), 0);
      ui.toggleLine(PalmLineCode.head);
      expect(c.read(palmResultUiProvider).line, PalmLineCode.head);
      ui.toggleLine(PalmLineCode.head);
      expect(c.read(palmResultUiProvider).line, isNull);
      ui.setLayer(PalmMapLayer.original);
      expect(c.read(palmResultUiProvider).layer, PalmMapLayer.original);
    });
  });

  group('PalmResultController', () {
    ProviderContainer make(FakePalmRepository repo) {
      final c = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
          palmRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('lần quét đã lưu: gọi máy chủ một lần', () async {
      final repo = FakePalmRepository();
      final c = make(repo);
      await c.read(authControllerProvider.future);
      final data = await c.read(palmResultProvider('scan-9').future);
      expect(data.scanId, 'scan-9');
      expect(repo.calls, ['scan']);
    });

    test('tải lỗi lúc đầu: ra lỗi, reload thành công thì có dữ liệu', () async {
      final repo = FakePalmRepository()
        ..failures['scan'] = [PalmException.of(PalmErrorKind.offline)];
      final c = make(repo);
      await c.read(authControllerProvider.future);
      final sub = c.listen(palmResultProvider('s'), (_, _) {});
      addTearDown(sub.close);
      await expectLater(
        c.read(palmResultProvider('s').future),
        throwsA(isA<PalmException>()),
      );
      expect(await c.read(palmResultProvider('s').notifier).reload(), isTrue);
      expect(c.read(palmResultProvider('s')).hasValue, isTrue);
    });

    test('reload lỗi khi đã có dữ liệu: giữ nội dung cũ, trả false', () async {
      final repo = FakePalmRepository();
      final c = make(repo);
      await c.read(authControllerProvider.future);
      final sub = c.listen(palmResultProvider('s'), (_, _) {});
      addTearDown(sub.close);
      await c.read(palmResultProvider('s').future);
      repo.failures['scan'] = [PalmException.of(PalmErrorKind.offline)];
      final ok = await c.read(palmResultProvider('s').notifier).reload();
      expect(ok, isFalse);
      expect(c.read(palmResultProvider('s')).hasValue, isTrue);
      expect(c.read(palmResultProvider('s')).hasError, isFalse);
    });

    test('delete gọi máy chủ xóa đúng lần quét', () async {
      final repo = FakePalmRepository();
      final c = make(repo);
      await c.read(authControllerProvider.future);
      final sub = c.listen(palmResultProvider('s'), (_, _) {});
      addTearDown(sub.close);
      await c.read(palmResultProvider('s').future);
      await c.read(palmResultProvider('s').notifier).delete();
      expect(repo.deleted, ['s']);
    });
  });

  group('PalmResultPage', () {
    late FakePalmRepository repo;
    late GoRouter router;

    Future<void> pumpPage(
      WidgetTester tester, {
      Size size = const Size(390, 844),
      int coinBalance = 5000,
    }) async {
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.runAsync(HeritageArt.preload);
      repo = FakePalmRepository()..coinBalance = coinBalance;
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
            path: AppRoute.coinPackages,
            builder: (_, _) => const Scaffold(body: Text('trang nạp xu')),
          ),
          GoRoute(
            path: AppRoute.palm,
            builder: (_, _) => const Scaffold(body: Text('trang đầu')),
            routes: [
              GoRoute(
                path: 'result/:scanId',
                builder: (_, s) =>
                    PalmResultPage(scanId: s.pathParameters['scanId']!),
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
      router.push(AppRoute.palmResultOf('scan-1'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('hiện bản đồ, 4 chủ đề, hồi đầu mở và các mục phụ', (
      tester,
    ) async {
      await pumpPage(tester);
      expect(find.text('Kết Quả Tuệ Chỉ (16 Hồi)'), findsOneWidget);
      expect(find.text('Tính Cách'), findsOneWidget);
      expect(find.text('Sự Nghiệp'), findsOneWidget);
      expect(find.text('Tình Duyên'), findsOneWidget);
      expect(find.text('Sức Khỏe'), findsOneWidget);
      expect(find.text('Đã mở khóa'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ảnh không tải được thì có nút "Tải lại ảnh"', (tester) async {
      await pumpPage(tester);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Tải lại ảnh'), findsOneWidget);
      await tester.tap(find.text('Tải lại ảnh'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(repo.calls.where((c) => c == 'scan').length, 2);
    });

    testWidgets('đổi chủ đề sang Sự Nghiệp, hồi bị khóa hiện nút mở khóa', (
      tester,
    ) async {
      await pumpPage(tester);
      await tester.tap(find.text('Sự Nghiệp'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('SỰ NGHIỆP'), findsWidgets);
      // Chọn một hồi khóa (hồi 2).
      await tester.tap(find.text('Hồi 2'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Đang khóa'), findsOneWidget);
      expect(find.text('Mở khóa hồi này'), findsOneWidget);
      await tester.tap(find.text('Mở khóa hồi này'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Mở Khóa Trọn Bộ 16 Hồi'), findsOneWidget);
    });

    Future<void> openUnlockFromLockedChapter(WidgetTester tester) async {
      await tester.tap(find.text('Sự Nghiệp'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Hồi 2'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.ensureVisible(find.text('Mở khóa hồi này'));
      await tester.pump();
      await tester.tap(find.text('Mở khóa hồi này'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('mở khóa: bảng hiện giá Xu, số dư; chưa bán gói PDF', (
      tester,
    ) async {
      await pumpPage(tester);
      await openUnlockFromLockedChapter(tester);
      expect(find.text('Mở Khóa Trọn Bộ 16 Hồi'), findsOneWidget);
      expect(find.text('1.950 Xu'), findsOneWidget);
      expect(find.text('2.950 Xu'), findsNothing);
      expect(find.textContaining('5000 Xu → còn 3050 Xu'), findsOneWidget);
      expect(find.text('Mở khóa · 1.950 Xu'), findsOneWidget);
      // Chưa trừ Xu chỉ vì mở bảng.
      expect(repo.checkouts, isEmpty);
    });

    testWidgets('mở khóa: xác nhận thì trừ đúng giá, hồi khóa thành mở', (
      tester,
    ) async {
      await pumpPage(tester);
      await openUnlockFromLockedChapter(tester);
      await tester.tap(find.text('Mở khóa · 1.950 Xu'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));

      expect(repo.checkouts, [('UNLOCK_SCAN', 1950)]);
      expect(find.text('Mở Khóa Trọn Bộ 16 Hồi'), findsNothing);
      expect(find.text('Mở khóa hồi này'), findsNothing);
      expect(find.text('Mở đủ 16 hồi'), findsNothing);
      expect(find.text('Đang khóa'), findsNothing);
      expect(find.text('Đã mở khóa'), findsOneWidget);
      expect(find.textContaining('Đã mở khóa trọn bộ'), findsOneWidget);
    });

    testWidgets('mở khóa: thiếu Xu thì dẫn sang nạp Xu, không trừ', (
      tester,
    ) async {
      await pumpPage(tester, coinBalance: 100);
      await openUnlockFromLockedChapter(tester);
      expect(find.text('Mở khóa · 1.950 Xu'), findsNothing);
      expect(find.textContaining('thiếu 1850 Xu'), findsOneWidget);
      await tester.tap(find.text('Nạp thêm Xu'));
      await tester.pumpAndSettle();
      expect(find.text('trang nạp xu'), findsOneWidget);
      expect(repo.checkouts, isEmpty);
    });

    testWidgets('mở khóa: "Mở đủ 16 hồi" ở chân thẻ cũng mở bảng', (
      tester,
    ) async {
      await pumpPage(tester);
      await tester.ensureVisible(find.text('Mở đủ 16 hồi'));
      await tester.pump();
      await tester.tap(find.text('Mở đủ 16 hồi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Mở Khóa Trọn Bộ 16 Hồi'), findsOneWidget);
    });

    testWidgets('mở khóa: không lấy được gói thì báo lỗi, thử lại được', (
      tester,
    ) async {
      await pumpPage(tester);
      repo.failures['products'] = [PalmException.of(PalmErrorKind.offline)];
      await openUnlockFromLockedChapter(tester);
      expect(
        find.text(PalmException.of(PalmErrorKind.offline).message),
        findsOneWidget,
      );
      await tester.tap(find.text('Thử lại'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Mở khóa · 1.950 Xu'), findsOneWidget);
    });

    testWidgets('"PDF / Thẻ" báo sắp ra mắt', (tester) async {
      await pumpPage(tester);
      await tester.tap(find.text('PDF / Thẻ'));
      await tester.pump();
      expect(find.textContaining('sẽ ra mắt'), findsOneWidget);
    });

    testWidgets(
      'xóa: hỏi xác nhận nêu rõ cả ảnh lẫn luận giải rồi về trang đầu',
      (tester) async {
        await pumpPage(tester);
        await tester.ensureVisible(find.text('Xóa ảnh NĐ13'));
        await tester.pump();
        await tester.tap(find.text('Xóa ảnh NĐ13'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Xóa ảnh và kết quả?'), findsOneWidget);
        expect(find.textContaining('luận giải 16 hồi'), findsOneWidget);
        expect(repo.deleted, isEmpty);

        await tester.tap(find.text('Xóa vĩnh viễn'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(repo.deleted, ['scan-1']);
        await tester.pumpAndSettle();
        expect(find.text('trang đầu'), findsOneWidget);
      },
    );

    testWidgets('xóa: "Giữ lại" không xóa gì', (tester) async {
      await pumpPage(tester);
      await tester.ensureVisible(find.text('Xóa ảnh NĐ13'));
      await tester.pump();
      await tester.tap(find.text('Xóa ảnh NĐ13'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Giữ lại'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(repo.deleted, isEmpty);
      expect(find.text('Kết Quả Tuệ Chỉ (16 Hồi)'), findsOneWidget);
    });

    testWidgets('xóa lỗi: báo lỗi và ở lại màn kết quả', (tester) async {
      await pumpPage(tester);
      repo.failures['delete'] = [PalmException.of(PalmErrorKind.offline)];
      await tester.ensureVisible(find.text('Xóa ảnh NĐ13'));
      await tester.pump();
      await tester.tap(find.text('Xóa ảnh NĐ13'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Xóa vĩnh viễn'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.text(PalmException.of(PalmErrorKind.offline).message),
        findsOneWidget,
      );
      expect(find.text('Kết Quả Tuệ Chỉ (16 Hồi)'), findsOneWidget);
    });

    testWidgets('tải lỗi: có thông báo và "Thử lại" tải được', (tester) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.runAsync(HeritageArt.preload);
      repo = FakePalmRepository()
        ..failures['scan'] = [PalmException.of(PalmErrorKind.offline)];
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
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: PalmResultPage(scanId: 'x')),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.text(PalmException.of(PalmErrorKind.offline).message),
        findsOneWidget,
      );
      await tester.tap(find.text('Thử lại'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Tính Cách'), findsOneWidget);
    });

    testWidgets('không tràn ở màn hẹp 288dp', (tester) async {
      await pumpPage(tester, size: const Size(288, 600));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    });
  });
}
