import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/palm/data/palm_camera.dart';
import 'package:tuvicuatoi/features/palm/data/palm_camera_gateway.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_camera_provider.dart';
import 'package:tuvicuatoi/features/palm/state/palm_camera_state.dart';

import 'palm_fakes.dart';

late FakeCameraGateway _gateway;
late ProviderContainer _container;
late Directory _tmp;

PalmCameraState get _state => _container.read(palmCameraProvider);
PalmCameraController get _camera =>
    _container.read(palmCameraProvider.notifier);

var _disposed = false;

/// Mỗi bài thử tự dọn container ngay khi xong (trước bước kiểm tra "không còn
/// bộ đếm giờ treo" của flutter_test).
void _cameraTest(String name, Future<void> Function(WidgetTester) body) {
  testWidgets(name, (tester) async {
    _setUp();
    try {
      await body(tester);
    } finally {
      if (!_disposed) _container.dispose();
      await tester.pump();
    }
  });
}

void _setUp() {
  _disposed = false;
  _gateway = FakeCameraGateway(_tmp);
  _container = ProviderContainer(
    overrides: [palmCameraGatewayProvider.overrideWithValue(_gateway)],
  );
  // Giữ provider sống (nó tự huỷ khi không ai nghe).
  _container.listen(palmCameraProvider, (_, _) {});
}

Future<void> _tick(WidgetTester tester, [Duration by = Duration.zero]) =>
    tester.pump(by);

void main() {
  setUp(() => _tmp = Directory.systemTemp.createTempSync('palm_cam_'));
  tearDown(() {
    try {
      _tmp.deleteSync(recursive: true);
    } on FileSystemException {
      // Thư mục tạm sẽ được hệ điều hành dọn.
    }
  });

  _cameraTest('mở camera sau, sẵn sàng chụp', (tester) async {
    await _camera.start();
    expect(_state.status, PalmCameraStatus.ready);
    expect(_state.lens, PalmLens.back);
    expect(_state.canSwitchLens, isTrue);
    expect(_gateway.opened, [PalmLens.back]);
  });

  _cameraTest('bị từ chối quyền / không có camera / lỗi', (tester) async {
    _gateway.openFailure = PalmCameraFailure.denied;
    await _camera.start();
    expect(_state.status, PalmCameraStatus.denied);

    _gateway.openFailure = PalmCameraFailure.failed;
    await _camera.start();
    expect(_state.status, PalmCameraStatus.failed);

    _gateway.openFailure = null;
    _gateway.available = {};
    await _camera.start();
    expect(_state.status, PalmCameraStatus.unavailable);
  });

  _cameraTest('máy chỉ có cam trước thì tự dùng cam trước', (tester) async {
    _gateway.available = {PalmLens.front};
    await _camera.start();
    expect(_state.lens, PalmLens.front);
    expect(_state.canSwitchLens, isFalse);
  });

  _cameraTest('tạm nghỉ đóng camera và tắt đèn; tiếp tục mở lại', (
    tester,
  ) async {
    await _camera.start();
    await _camera.toggleTorch();
    expect(_state.torchOn, isTrue);
    final first = _gateway.last!;

    await _camera.pause();
    expect(first.disposed, isTrue);
    expect(_state.status, PalmCameraStatus.paused);
    expect(_state.torchOn, isFalse);
    expect(_state.session, isNull);

    await _camera.resume();
    expect(_state.ready, isTrue);
    expect(_gateway.sessions, hasLength(2));
    expect(identical(_gateway.last, first), isFalse);
  });

  _cameraTest('tạm nghỉ khi camera còn đang mở: phiên mở xong bị đóng ngay', (
    tester,
  ) async {
    final hold = _gateway.holdOpen = Completer<void>();
    final starting = _camera.start();
    await _tick(tester);
    expect(_state.status, PalmCameraStatus.starting);

    await _camera.pause();
    hold.complete();
    await starting;
    expect(_state.status, PalmCameraStatus.paused);
    expect(_gateway.last!.disposed, isTrue);
  });

  _cameraTest('đổi camera: đóng phiên cũ, mở cam trước', (tester) async {
    await _camera.start();
    final back = _gateway.last!;
    await _camera.switchLens();
    expect(back.disposed, isTrue);
    expect(_state.lens, PalmLens.front);
    expect(_state.ready, isTrue);
    expect(_gateway.opened, [PalmLens.back, PalmLens.front]);
  });

  _cameraTest('chỉ một camera thì không đổi được', (tester) async {
    _gateway.available = {PalmLens.back};
    await _camera.start();
    await _camera.switchLens();
    expect(_gateway.opened, [PalmLens.back]);
  });

  _cameraTest('đèn pin: bật/tắt; máy không có đèn thì giữ tắt', (tester) async {
    await _camera.start();
    await _camera.toggleTorch();
    expect(_state.torchOn, isTrue);
    expect(_gateway.last!.torchOn, isTrue);
    await _camera.toggleTorch();
    expect(_state.torchOn, isFalse);

    _gateway.torchWorks = false;
    await _camera.start(lens: PalmLens.back);
    await _camera.toggleTorch();
    expect(_state.torchOn, isFalse);
  });

  _cameraTest('chụp: đếm 1,5 giây rồi trả đường dẫn ảnh', (tester) async {
    await _camera.start();
    final shot = _camera.shoot();
    expect(_state.counting, isTrue);

    await _tick(tester, const Duration(milliseconds: 1400));
    expect(_gateway.last!.shots, 0);
    await _tick(tester, const Duration(milliseconds: 200));
    final path = await shot;
    expect(path, isNotNull);
    expect(File(path!).existsSync(), isTrue);
    expect(_state.counting, isFalse);
    expect(_state.capturing, isFalse);
    expect(_state.ready, isTrue);
  });

  _cameraTest('bấm chụp hai lần chỉ chụp một ảnh', (tester) async {
    await _camera.start();
    final first = _camera.shoot();
    expect(await _camera.shoot(), isNull);
    await _tick(tester, PalmCameraController.countdown);
    await first;
    expect(_gateway.last!.shots, 1);
  });

  _cameraTest('huỷ giữa lúc đếm: không chụp', (tester) async {
    await _camera.start();
    final shot = _camera.shoot();
    await _tick(tester, const Duration(milliseconds: 500));
    _camera.cancelCountdown();
    expect(await shot, isNull);
    await _tick(tester, const Duration(seconds: 3));
    expect(_gateway.last!.shots, 0);
    expect(_state.counting, isFalse);
  });

  _cameraTest('ẩn app giữa lúc đếm: huỷ chụp và đóng camera', (tester) async {
    await _camera.start();
    final shot = _camera.shoot();
    await _tick(tester, const Duration(milliseconds: 600));
    await _camera.pause();
    expect(await shot, isNull);
    await _tick(tester, const Duration(seconds: 3));
    expect(_gateway.last!.shots, 0);
    expect(_gateway.last!.disposed, isTrue);
  });

  _cameraTest('chụp lỗi: trả null và báo camera lỗi', (tester) async {
    await _camera.start();
    _gateway.last!.captureError = StateError('hỏng');
    final shot = _camera.shoot();
    await _tick(tester, PalmCameraController.countdown);
    expect(await shot, isNull);
    expect(_state.status, PalmCameraStatus.failed);
    expect(_state.capturing, isFalse);
  });

  _cameraTest('để yên quá 90 giây thì tự đóng camera; chạm thì kéo dài', (
    tester,
  ) async {
    await _camera.start();
    await _tick(tester, const Duration(seconds: 60));
    _camera.touch();
    await _tick(tester, const Duration(seconds: 60));
    expect(_state.ready, isTrue, reason: 'đã chạm ở giây 60');

    await _tick(tester, const Duration(seconds: 31));
    expect(_state.status, PalmCameraStatus.paused);
    expect(_gateway.last!.disposed, isTrue);
  });

  _cameraTest('lấy nét theo điểm chạm và lật khung', (tester) async {
    await _camera.start();
    await _camera.focusAt(const Offset(.3, .6));
    expect(_gateway.last!.focusCalls, [const Offset(.3, .6)]);
    expect(_state.flipped, isFalse);
    _camera.toggleFlip();
    expect(_state.flipped, isTrue);
  });

  _cameraTest('rời màn (huỷ provider) đóng camera', (tester) async {
    await _camera.start();
    final session = _gateway.last!;
    _disposed = true;
    _container.dispose();
    await tester.pump();
    expect(session.disposed, isTrue);
  });
}
