import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/core/widgets/heritage/heritage_caps_button.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/horoscope/presentation/controllers/my_charts_controller.dart';
import 'package:tuvicuatoi/features/palm/data/palm_photo_picker.dart';
import 'package:tuvicuatoi/features/palm/data/palm_repository.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_error.dart';
import 'package:tuvicuatoi/features/palm/presentation/pages/palm_result_page.dart';
import 'package:tuvicuatoi/features/palm/presentation/pages/palm_review_page.dart';
import 'package:tuvicuatoi/features/palm/presentation/pages/palm_scan_page.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_draft_provider.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_scan_flow_provider.dart';

import 'palm_fakes.dart';

class _NoCharts extends MyChartsController {
  @override
  Future<void> load() async {}
}

late FakePalmRepository _repo;
late FakePalmPicker _picker;
late ProviderContainer _container;
late GoRouter _router;
late Directory _tmp;

/// Dựng ứng dụng với bản nháp đã có ảnh, rồi mở thẳng màn xem lại.
Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  int photoWidth = 800,
  int photoHeight = 1000,
  String start = AppRoute.palmReview,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _repo = FakePalmRepository();
  _picker = FakePalmPicker();
  _container = ProviderContainer(
    overrides: [
      authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
      myChartsControllerProvider.overrideWith(_NoCharts.new),
      palmRepositoryProvider.overrideWithValue(_repo),
      palmPhotoPickerProvider.overrideWithValue(_picker),
    ],
  );
  addTearDown(_container.dispose);
  await tester.runAsync(() async {
    await _container.read(authControllerProvider.future);
    final file = File('${_tmp.path}/tay.png')
      ..writeAsBytesSync(palmTestPng(photoWidth, photoHeight));
    _picker.result = file.path;
    await _container
        .read(palmDraftProvider.notifier)
        .pick(PalmPhotoSource.camera);
  });
  _router = GoRouter(
    initialLocation: AppRoute.palm,
    routes: [
      GoRoute(
        path: AppRoute.palm,
        builder: (_, _) => const Scaffold(body: Text('trang đầu')),
        routes: [
          GoRoute(path: 'review', builder: (_, _) => const PalmReviewPage()),
          GoRoute(path: 'scan', builder: (_, _) => const PalmScanPage()),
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
      container: _container,
      child: MaterialApp.router(routerConfig: _router),
    ),
  );
  await tester.pump();
  _router.push(start);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Cho phần I/O thật (đọc ảnh) chạy xong rồi dựng lại.
Future<void> _settleIo(WidgetTester tester) async {
  // Đọc tệp rồi đọc kích thước ảnh là nhiều chặng I/O thật nối nhau.
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump();
  }
  await tester.pump(const Duration(milliseconds: 100));
}

bool _enabled(WidgetTester tester, String label) =>
    tester
        .widget<HeritageCapsButton>(
          find.widgetWithText(HeritageCapsButton, label),
        )
        .onPressed !=
    null;

void main() {
  setUp(() => _tmp = Directory.systemTemp.createTempSync('palm_ritual_'));
  tearDown(() {
    try {
      _tmp.deleteSync(recursive: true);
    } on FileSystemException {
      // Thư mục tạm của hệ điều hành sẽ tự dọn.
    }
  });

  group('TC-03 xem lại ảnh', () {
    testWidgets('hiện hướng dẫn, mẹo chụp và kích thước ảnh thật', (
      tester,
    ) async {
      await _pump(tester);
      await _settleIo(tester);
      expect(find.text('Xem Lại Ảnh Bàn Tay'), findsOneWidget);
      expect(find.text('BẢN GHI SINH TRẮC'), findsOneWidget);
      expect(find.text('Đủ ánh sáng'), findsOneWidget);
      expect(find.text('Mã hóa NĐ13'), findsOneWidget);
      expect(find.textContaining('800×1000'), findsOneWidget);
      expect(find.textContaining('nên chụp gần hơn'), findsNothing);
      // Không khẳng định "rõ nét": việc đó do máy chủ đánh giá.
      expect(find.textContaining('Rõ nét'), findsNothing);
      expect(find.textContaining('Đạt chuẩn'), findsNothing);
    });

    testWidgets('ảnh nhỏ thì nhắc chụp gần hơn', (tester) async {
      await _pump(tester, photoWidth: 300, photoHeight: 360);
      await _settleIo(tester);
      expect(find.textContaining('300×360'), findsOneWidget);
      expect(find.textContaining('nên chụp gần hơn'), findsOneWidget);
    });

    testWidgets('"Chụp lại" bỏ ảnh và về màn đầu', (tester) async {
      await _pump(tester);
      await tester.tap(find.text('Chụp lại'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('trang đầu'), findsOneWidget);
      expect(_container.read(palmDraftProvider).photoPath, isNull);
    });

    testWidgets('"Phân tích ngay" mở nghi lễ quét và bắt đầu chạy', (
      tester,
    ) async {
      await _pump(tester);
      _repo.holds['upload'] = Completer<void>();
      await tester.tap(find.text('Phân tích ngay →'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Nghi Lễ Quét U-Net'), findsOneWidget);
      expect(_repo.calls, ['upload']);
      _repo.holds['upload']!.complete();
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets('không tràn ở màn hẹp 288dp', (tester) async {
      await _pump(tester, size: const Size(288, 560));
      await _settleIo(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('TC-04 nghi lễ quét', () {
    Future<void> openScan(WidgetTester tester) async {
      await _pump(tester, start: AppRoute.palmReview);
      _router.push(AppRoute.palmScan);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('đang chạy: bước 1 chạy, nút khóa, có tia quét', (
      tester,
    ) async {
      await _pump(tester, start: AppRoute.palmReview);
      _repo.holds['upload'] = Completer<void>();
      _router.push(AppRoute.palmScan);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Bước 1/3'), findsOneWidget);
      expect(find.text('1. Tải ảnh & định vị bàn tay'), findsOneWidget);
      expect(find.text('Đang chạy'), findsOneWidget);
      expect(find.text('Chờ'), findsNWidgets(2));
      expect(find.text('Đang tải ảnh lên máy chủ'), findsOneWidget);
      expect(_enabled(tester, 'Đang giải mã…'), isFalse);
      _repo.holds['upload']!.complete();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('xong cả 3 bước: hiện tay, thời gian thật và nút xem kết quả', (
      tester,
    ) async {
      await openScan(tester);
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Hoàn tất'), findsOneWidget);
      expect(find.text('TAY TRÁI · TIÊN THIÊN'), findsOneWidget);
      expect(find.text('Đã giải mã xong'), findsOneWidget);
      expect(find.textContaining('s'), findsWidgets);
      expect(_enabled(tester, 'Xem Bản Đồ 16 Hồi →'), isTrue);
      expect(_repo.calls, ['upload', 'analyze', 'interpret']);
      // Quét xong thì làm mới lịch sử để lần quét mới có mặt ở "Kết quả cũ".
      expect(_repo.historyCalls, greaterThan(0));

      await tester.tap(find.text('Xem Bản Đồ 16 Hồi →'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('Kết Quả Tuệ Chỉ (16 Hồi)'), findsOneWidget);
      // Dùng ngay kết quả vừa quét, không gọi máy chủ lấy lại.
      expect(_repo.calls, ['upload', 'analyze', 'interpret']);
      // Quay lại về trang đầu, không quay về màn quét.
      _router.pop();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1)); // chờ lượt dọn ảnh nháp
      expect(find.text('Nghi Lễ Quét U-Net'), findsNothing);
    });

    testWidgets('quét xong tự mở màn kết quả sau một nhịp ngắn', (
      tester,
    ) async {
      await openScan(tester);
      expect(find.text('Hoàn tất'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('Kết Quả Tuệ Chỉ (16 Hồi)'), findsOneWidget);
      // Quét xong, màn quét đã rời: bản nháp ảnh được dọn nhưng kết quả vẫn hiện.
      await tester.pump(const Duration(milliseconds: 900));
      expect(_container.read(palmDraftProvider).photoPath, isNull);
      expect(find.text('Kết Quả Tuệ Chỉ (16 Hồi)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('lỗi máy chủ: báo lỗi, thử lại chạy tiếp và hoàn tất', (
      tester,
    ) async {
      await _pump(tester, start: AppRoute.palmReview);
      _repo.failures['analyze'] = [PalmException.of(PalmErrorKind.server)];
      _router.push(AppRoute.palmScan);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Gặp lỗi'), findsOneWidget);
      expect(find.text('Lỗi'), findsOneWidget);
      expect(
        find.text(PalmException.of(PalmErrorKind.server).message),
        findsOneWidget,
      );
      expect(_enabled(tester, 'Thử lại'), isTrue);

      await tester.tap(find.text('Thử lại'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Hoàn tất'), findsOneWidget);
      expect(_repo.calls.where((c) => c == 'upload'), hasLength(1));
    });

    testWidgets('ảnh mờ: chỉ cho chọn ảnh khác, về màn đầu và bỏ ảnh', (
      tester,
    ) async {
      await _pump(tester, start: AppRoute.palmReview);
      _repo.failures['upload'] = [PalmException.of(PalmErrorKind.blurry)];
      _router.push(AppRoute.palmScan);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Thử lại'), findsNothing);
      await tester.tap(find.text('Chọn ảnh khác'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('trang đầu'), findsOneWidget);
      expect(_container.read(palmDraftProvider).photoPath, isNull);
    });

    testWidgets('bị giới hạn tần suất: khóa nút và đếm ngược', (tester) async {
      await _pump(tester, start: AppRoute.palmReview);
      _repo.failures['upload'] = [
        PalmException.of(
          PalmErrorKind.rateLimited,
          retryAfter: const Duration(seconds: 3),
        ),
      ];
      _router.push(AppRoute.palmScan);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Thử lại sau 3s'), findsOneWidget);
      expect(_enabled(tester, 'Thử lại sau 3s'), isFalse);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Thử lại'), findsOneWidget);
      expect(_enabled(tester, 'Thử lại'), isTrue);
    });

    testWidgets('thoát khi đang chạy: hỏi xác nhận, "Tiếp tục" thì ở lại', (
      tester,
    ) async {
      await _pump(tester, start: AppRoute.palmReview);
      _repo.holds['upload'] = Completer<void>();
      _router.push(AppRoute.palmScan);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.bySemanticsLabel('Quay lại').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Dừng giải mã?'), findsOneWidget);

      await tester.tap(find.text('Tiếp tục'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Dừng giải mã?'), findsNothing);
      expect(find.text('Nghi Lễ Quét U-Net'), findsOneWidget);
      expect(_container.read(palmScanFlowProvider).running, isTrue);
      _repo.holds['upload']!.complete();
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('xác nhận dừng: huỷ lượt chạy và về màn xem lại', (
      tester,
    ) async {
      await _pump(tester, start: AppRoute.palmReview);
      final hold = _repo.holds['upload'] = Completer<void>();
      _router.push(AppRoute.palmScan);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.bySemanticsLabel('Quay lại').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Dừng lại'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Xem Lại Ảnh Bàn Tay'), findsOneWidget);
      hold.complete();
      await tester.pump(const Duration(milliseconds: 100));
      expect(_container.read(palmScanFlowProvider).running, isFalse);
      expect(_repo.calls, ['upload']);
    });

    testWidgets('xong rồi thì thoát không phải xác nhận', (tester) async {
      await openScan(tester);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.bySemanticsLabel('Quay lại').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Dừng giải mã?'), findsNothing);
      expect(find.text('Xem Lại Ảnh Bàn Tay'), findsOneWidget);
    });

    testWidgets('không tràn ở màn hẹp 288dp khi đang báo lỗi', (tester) async {
      await _pump(
        tester,
        size: const Size(288, 600),
        start: AppRoute.palmReview,
      );
      _repo.failures['analyze'] = [PalmException.of(PalmErrorKind.server)];
      _router.push(AppRoute.palmScan);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      expect(find.text('Gặp lỗi'), findsOneWidget);
    });
  });
}
