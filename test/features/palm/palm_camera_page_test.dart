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
import 'package:tuvicuatoi/features/palm/data/palm_camera.dart';
import 'package:tuvicuatoi/features/palm/data/palm_camera_gateway.dart';
import 'package:tuvicuatoi/features/palm/data/palm_photo_picker.dart';
import 'package:tuvicuatoi/features/palm/data/palm_repository.dart';
import 'package:tuvicuatoi/features/palm/presentation/pages/palm_camera_page.dart';
import 'package:tuvicuatoi/features/palm/presentation/pages/palm_review_page.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_camera_provider.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_draft_provider.dart';
import 'package:tuvicuatoi/features/palm/state/palm_camera_state.dart';

import 'palm_fakes.dart';

class _NoCharts extends MyChartsController {
  @override
  Future<void> load() async {}
}

late FakeCameraGateway _gateway;
late FakePalmPicker _picker;
late ProviderContainer _container;
late GoRouter _router;
late Directory _tmp;

PalmCameraState get _cam => _container.read(palmCameraProvider);

/// Mở thẳng màn camera (trên một màn đầu giả).
Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  PalmCameraFailure? failure,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _gateway = FakeCameraGateway(_tmp)..openFailure = failure;
  _picker = FakePalmPicker();
  _container = ProviderContainer(
    overrides: [
      authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
      myChartsControllerProvider.overrideWith(_NoCharts.new),
      palmRepositoryProvider.overrideWithValue(FakePalmRepository()),
      palmPhotoPickerProvider.overrideWithValue(_picker),
      palmCameraGatewayProvider.overrideWithValue(_gateway),
    ],
  );
  _router = GoRouter(
    initialLocation: AppRoute.palm,
    routes: [
      GoRoute(
        path: AppRoute.palm,
        builder: (_, _) => const Scaffold(body: Text('trang đầu')),
        routes: [
          GoRoute(path: 'camera', builder: (_, _) => const PalmCameraPage()),
          GoRoute(path: 'review', builder: (_, _) => const PalmReviewPage()),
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
  _router.push(AppRoute.palmCamera);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

/// Rời màn camera và dọn container trước khi bài thử kết thúc.
Future<void> _finish(WidgetTester tester) async {
  _router.go(AppRoute.palm);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
  _container.dispose();
  await tester.pump();
}

Future<void> _io(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 80)),
  );
  await tester.pumpAndSettle();
}

bool _enabled(WidgetTester tester, String label) =>
    tester
        .widget<HeritageCapsButton>(
          find.widgetWithText(HeritageCapsButton, label),
        )
        .onPressed !=
    null;

void main() {
  setUp(() => _tmp = Directory.systemTemp.createTempSync('palm_campage_'));
  tearDown(() {
    try {
      _tmp.deleteSync(recursive: true);
    } on FileSystemException {
      // Thư mục tạm của hệ điều hành sẽ tự dọn.
    }
  });

  testWidgets('hiện khung ngắm, mẹo, chú thích và các nút điều khiển', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Camera AR Soi Bàn Tay'), findsOneWidget);
    expect(find.byKey(const ValueKey('fake-preview')), findsOneWidget);
    expect(find.text('KHUNG CĂN BÀN TAY'), findsOneWidget);
    expect(find.text('Đủ sáng'), findsOneWidget);
    expect(find.text('Sinh'), findsOneWidget);
    expect(find.text('Định Mệnh'), findsOneWidget);
    expect(find.text('Lật khung'), findsOneWidget);
    expect(find.text('Cam sau'), findsOneWidget);
    expect(
      find.text('Đặt bàn tay vào khung rồi chạm nút chụp'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await _finish(tester);
  });

  testWidgets('chạm nút chụp: đếm 1,5 giây, lưu ảnh, sang màn xem lại', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.bySemanticsLabel('Chụp ảnh'));
    await tester.pump();
    expect(find.text('Giữ yên… sẽ chụp sau 1,5 giây'), findsOneWidget);
    expect(_gateway.last!.shots, 0);

    await tester.pump(const Duration(milliseconds: 1600));
    await _io(tester);

    expect(_gateway.last!.shots, 1);
    expect(find.text('Xem Lại Ảnh Bàn Tay'), findsOneWidget);
    final draft = _container.read(palmDraftProvider);
    expect(draft.photoPath, isNotNull);
    expect(draft.source, PalmPhotoSource.camera);
    expect(draft.ownsFile, isTrue);
    // Camera đã đóng khi sang màn xem lại.
    expect(_gateway.last!.disposed, isTrue);
    await _finish(tester);
  });

  testWidgets('chạm lần nữa khi đang đếm thì huỷ chụp', (tester) async {
    await _pump(tester);
    await tester.tap(find.bySemanticsLabel('Chụp ảnh'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.bySemanticsLabel('Huỷ chụp'));
    await tester.pump(const Duration(seconds: 3));
    expect(_gateway.last!.shots, 0);
    expect(find.text('Camera AR Soi Bàn Tay'), findsOneWidget);
    expect(_cam.counting, isFalse);
    await _finish(tester);
  });

  testWidgets('"Chụp lại" ở màn xem lại quay về camera và bỏ ảnh nháp', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.bySemanticsLabel('Chụp ảnh'));
    await tester.pump(const Duration(milliseconds: 1600));
    await _io(tester);
    await tester.tap(find.text('Chụp lại'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _io(tester);

    expect(find.text('Camera AR Soi Bàn Tay'), findsOneWidget);
    expect(_container.read(palmDraftProvider).photoPath, isNull);
    await _finish(tester);
  });

  testWidgets('nút đèn bật rồi tắt', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Đèn'));
    await tester.pump();
    expect(_cam.torchOn, isTrue);
    expect(_gateway.last!.torchOn, isTrue);
    await tester.tap(find.text('Đèn'));
    await tester.pump();
    expect(_cam.torchOn, isFalse);
    await _finish(tester);
  });

  testWidgets('đổi sang cam trước thì khoá nút đèn', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Cam sau'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Cam trước'), findsOneWidget);
    expect(_cam.lens, PalmLens.front);
    expect(_enabled(tester, 'Đèn'), isFalse);
    await _finish(tester);
  });

  testWidgets('lật khung đổi trạng thái', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Lật khung'));
    await tester.pump();
    expect(_cam.flipped, isTrue);
    await _finish(tester);
  });

  testWidgets('chạm vào ảnh xem trước để lấy nét', (tester) async {
    await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('fake-preview')));
    await tester.pump();
    expect(_gateway.last!.focusCalls, hasLength(1));
    await _finish(tester);
  });

  testWidgets('ẩn app thì đóng camera, mở lại app thì mở lại', (tester) async {
    await _pump(tester);
    final first = _gateway.last!;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    await tester.pump();
    expect(first.disposed, isTrue);
    expect(find.text('Chạm để tiếp tục'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(_cam.ready, isTrue);
    expect(_gateway.sessions, hasLength(2));
    await _finish(tester);
  });

  testWidgets('để yên 90 giây: tự đóng, chạm "tiếp tục" mở lại', (
    tester,
  ) async {
    await _pump(tester);
    await tester.pump(const Duration(seconds: 91));
    expect(find.text('Chạm để tiếp tục'), findsOneWidget);
    expect(_gateway.last!.disposed, isTrue);

    await tester.tap(find.text('Chạm để tiếp tục'));
    await tester.pump();
    await tester.pump();
    expect(_cam.ready, isTrue);
    await _finish(tester);
  });

  testWidgets('thiếu quyền: báo cách khắc phục, chọn ảnh từ thư viện được', (
    tester,
  ) async {
    await _pump(tester, failure: PalmCameraFailure.denied);
    expect(find.textContaining('chưa được cấp quyền camera'), findsOneWidget);
    expect(find.byKey(const ValueKey('fake-preview')), findsNothing);

    final photo = File('${_tmp.path}/thuvien.jpg')..writeAsBytesSync([1, 2, 3]);
    _picker.result = photo.path;
    await tester.tap(find.text('Chọn ảnh từ thư viện'));
    await _io(tester);
    expect(find.text('Xem Lại Ảnh Bàn Tay'), findsOneWidget);
    // Ảnh thư viện không phải của app: không bao giờ bị xoá.
    expect(_container.read(palmDraftProvider).ownsFile, isFalse);
    await _finish(tester);
    expect(photo.existsSync(), isTrue);
  });

  testWidgets('máy không có camera: vẫn có lối chọn ảnh', (tester) async {
    await _pump(tester, failure: PalmCameraFailure.unavailable);
    expect(find.textContaining('không có camera dùng được'), findsOneWidget);
    expect(find.text('Dùng camera hệ thống'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('camera lỗi: có nút thử lại', (tester) async {
    await _pump(tester, failure: PalmCameraFailure.failed);
    expect(find.text('Thử lại'), findsOneWidget);
    _gateway.openFailure = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pump();
    await tester.pump();
    expect(_cam.ready, isTrue);
    await _finish(tester);
  });

  testWidgets('quay lại đóng camera', (tester) async {
    await _pump(tester);
    final session = _gateway.last!;
    await tester.tap(find.bySemanticsLabel('Quay lại'));
    await tester.pumpAndSettle();
    expect(find.text('trang đầu'), findsOneWidget);
    expect(session.disposed, isTrue);
    await _finish(tester);
  });

  testWidgets('không tràn ở màn hẹp 288dp', (tester) async {
    await _pump(tester, size: const Size(288, 560));
    expect(tester.takeException(), isNull);
    await _finish(tester);
  });
}
