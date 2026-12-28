import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/palm/data/palm_repository.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_analysis.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_compare.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_enums.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_error.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_reading.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_result.dart';
import 'package:tuvicuatoi/features/palm/presentation/pages/palm_result_page.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_result_ui_provider.dart';
import 'package:tuvicuatoi/features/palm/state/palm_result_ui_state.dart';

import 'palm_fakes.dart';

PalmResultData _data(String id, PalmHand? hand) => PalmResultData(
  scanId: id,
  analysis: PalmAnalysis.fromJson(palmFixture('analyze_sample')),
  reading: PalmReading.fromJson(palmFixture('interpret_locked_sample')),
  hand: hand,
  gender: PalmGender.male,
);

void main() {
  group('pickOtherHandScan', () {
    final history = [
      palmSummary('l-new', hand: 'left', createdAt: '2026-12-25T00:00:00Z'),
      palmSummary('r-old', hand: 'right', createdAt: '2026-12-01T00:00:00Z'),
      palmSummary('r-new', hand: 'right', createdAt: '2026-12-20T00:00:00Z'),
      palmSummary('r-female', hand: 'right', gender: 'FEMALE'),
      palmSummary('r-nodraft', hand: 'right', hasReading: false),
    ];

    test('lấy tay đối diện, cùng giới, có luận giải, mới nhất', () {
      final pick = pickOtherHandScan(
        history,
        currentScanId: 'l-new',
        hand: PalmHand.left,
        gender: PalmGender.male,
      );
      expect(pick?.scanId, 'r-new');
    });

    test('không có tay kia / không biết tay thì null', () {
      expect(
        pickOtherHandScan(
          [palmSummary('a', hand: 'left')],
          currentScanId: 'x',
          hand: PalmHand.left,
          gender: PalmGender.male,
        ),
        isNull,
      );
      expect(
        pickOtherHandScan(
          history,
          currentScanId: 'x',
          hand: null,
          gender: PalmGender.male,
        ),
        isNull,
      );
    });

    test('không chọn chính lần quét hiện tại', () {
      final pick = pickOtherHandScan(
        [palmSummary('r1', hand: 'right')],
        currentScanId: 'r1',
        hand: PalmHand.left,
        gender: PalmGender.male,
      );
      expect(pick, isNull);
    });
  });

  group('PalmHandPair', () {
    test('tay trái luôn bên trái dù lần quét hiện tại là tay nào', () {
      final l = _data('l', PalmHand.left);
      final r = _data('r', PalmHand.right);
      expect(PalmHandPair.of(l, r)?.left.scanId, 'l');
      expect(PalmHandPair.of(r, l)?.left.scanId, 'l');
      expect(PalmHandPair.of(r, l)?.right.scanId, 'r');
    });

    test('cùng một tay hoặc chưa biết tay thì không ghép', () {
      expect(
        PalmHandPair.of(_data('a', PalmHand.left), _data('b', PalmHand.left)),
        isNull,
      );
      expect(
        PalmHandPair.of(_data('a', null), _data('b', PalmHand.left)),
        isNull,
      );
    });

    test('bảng so sánh có 4 đường, đánh dấu giống nhau', () {
      final pair = PalmHandPair.of(
        _data('l', PalmHand.left),
        _data('r', PalmHand.right),
      )!;
      expect(pair.rows.map((r) => r.code), [
        PalmLineCode.life,
        PalmLineCode.head,
        PalmLineCode.heart,
        PalmLineCode.fate,
      ]);
      // Hai bản mẫu giống hệt nhau nên mọi đường đều "giống nhau".
      expect(pair.rows.every((r) => r.same), isTrue);
    });
  });

  group('lớp So Sánh 2 Tay trên màn kết quả', () {
    late FakePalmRepository repo;
    late ProviderContainer container;

    Future<void> pumpPage(
      WidgetTester tester, {
      List<dynamic>? history,
      Size size = const Size(390, 1200),
    }) async {
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.runAsync(HeritageArt.preload);
      repo = FakePalmRepository()
        ..historyItems = [
          palmSummary('scan-1', hand: 'left'),
          ...?history?.cast(),
        ];
      container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
          palmRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);
      await tester.runAsync(
        () => container.read(authControllerProvider.future),
      );
      final router = GoRouter(
        initialLocation: AppRoute.palm,
        routes: [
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

    Future<void> openCompare(WidgetTester tester) async {
      await tester.tap(find.text('So Sánh 2 Tay'));
      await tester.pump();
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets('có nút So Sánh 2 Tay; chưa mở thì không gọi thêm máy chủ', (
      tester,
    ) async {
      await pumpPage(tester);
      expect(find.text('So Sánh 2 Tay'), findsOneWidget);
      expect(repo.calls.where((c) => c == 'scan').length, 1);
    });

    testWidgets('chưa quét tay kia: báo rõ và mời quét tay còn lại', (
      tester,
    ) async {
      await pumpPage(tester);
      await openCompare(tester);
      expect(find.textContaining('chưa có lần quét tay phải'), findsOneWidget);
      expect(find.text('Quét tay còn lại'), findsOneWidget);
      await tester.tap(find.text('Quét tay còn lại'));
      await tester.pumpAndSettle();
      expect(find.text('trang đầu'), findsOneWidget);
    });

    testWidgets('có đủ hai tay: hiện hai nhãn tay và bảng 4 đường', (
      tester,
    ) async {
      await pumpPage(
        tester,
        history: [palmSummary('scan-r', hand: 'right', title: 'Tay phải')],
      );
      await openCompare(tester);
      expect(find.text('Tay trái · Tiên Thiên'), findsOneWidget);
      expect(find.text('Tay phải · Hậu Thiên'), findsOneWidget);
      expect(find.text('Hai tay giống nhau'), findsWidgets);
      // Đã gọi lấy lần quét còn lại đúng một lần.
      expect(repo.calls.where((c) => c == 'scan').length, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('chạm hàng trong bảng làm sáng đường và giữ ở lớp so sánh', (
      tester,
    ) async {
      await pumpPage(tester, history: [palmSummary('scan-r', hand: 'right')]);
      await openCompare(tester);
      await tester.tap(find.text('Sinh Đạo').first);
      await tester.pump();
      final ui = container.read(palmResultUiProvider);
      expect(ui.line, PalmLineCode.life);
      expect(ui.layer, PalmMapLayer.dual);
    });

    testWidgets('lấy lần quét kia lỗi: báo lỗi, thử lại được', (tester) async {
      await pumpPage(tester, history: [palmSummary('scan-r', hand: 'right')]);
      repo.failures['scan'] = [PalmException.of(PalmErrorKind.offline)];
      await openCompare(tester);
      expect(
        find.text(PalmException.of(PalmErrorKind.offline).message),
        findsOneWidget,
      );
      await tester.tap(find.text('Thử lại'));
      await tester.pump();
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Tay phải · Hậu Thiên'), findsOneWidget);
    });

    testWidgets('quay về Lớp Phân Tích thì hiện lại ảnh và chú giải', (
      tester,
    ) async {
      await pumpPage(tester, history: [palmSummary('scan-r', hand: 'right')]);
      await openCompare(tester);
      await tester.tap(find.text('Lớp Phân Tích'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('Sinh Đạo:'), findsWidgets);
      expect(find.text('Tay phải · Hậu Thiên'), findsNothing);
    });

    testWidgets('không tràn ở màn hẹp 288dp', (tester) async {
      await pumpPage(
        tester,
        size: const Size(288, 900),
        history: [palmSummary('scan-r', hand: 'right')],
      );
      await openCompare(tester);
      expect(tester.takeException(), isNull);
    });
  });
}
