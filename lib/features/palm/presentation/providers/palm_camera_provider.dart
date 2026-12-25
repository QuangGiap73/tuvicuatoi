import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/palm_camera.dart';
import '../../data/palm_camera_gateway.dart';
import '../../state/palm_camera_state.dart';

/// Điều khiển camera chụp bàn tay, chú trọng không làm máy nóng:
///
/// * Chỉ mở camera khi màn đang hiện: ẩn app / thoát màn là đóng ngay.
/// * Để yên quá [idleTimeout] thì tự đóng (hiện nút "Chạm để tiếp tục").
/// * Chỉ có hình xem trước + một lần chụp, không phân tích từng khung hình.
/// * Đèn pin luôn tắt khi đóng camera.
class PalmCameraController extends Notifier<PalmCameraState> {
  /// Thời gian giữ yên trước khi chụp ("Giữ yên 1.5s").
  static const countdown = Duration(milliseconds: 1500);

  /// Để yên lâu hơn mức này thì đóng camera.
  static const idleTimeout = Duration(seconds: 90);

  /// Tăng mỗi lần mở/đóng để bỏ qua kết quả của lượt cũ.
  int _generation = 0;
  Timer? _idle;
  Timer? _shutter;
  Completer<String?>? _shot;

  /// Phiên đang mở, giữ riêng vì Riverpod cấm đọc `state` khi huỷ provider.
  PalmCameraSession? _open;

  PalmCameraGateway get _gateway => ref.read(palmCameraGatewayProvider);

  @override
  PalmCameraState build() {
    ref.onDispose(() {
      _generation++;
      _idle?.cancel();
      _shutter?.cancel();
      final session = _open;
      _open = null;
      if (session != null) unawaited(session.dispose());
      final shot = _shot;
      if (shot != null && !shot.isCompleted) shot.complete(null);
    });
    return const PalmCameraState();
  }

  /// Mở camera (lần đầu vào màn, hoặc tiếp tục sau khi tạm nghỉ).
  Future<void> start({PalmLens? lens}) async {
    if (state.ready && lens == null) return;
    final generation = ++_generation;
    final target = lens ?? state.lens;
    final previous = _open;
    _open = null;
    state = state.copyWith(
      status: PalmCameraStatus.starting,
      lens: target,
      torchOn: false,
      clearSession: true,
    );
    // Phiên cũ (đổi ống kính, thử lại sau lỗi) phải đóng trước khi mở phiên mới.
    if (previous != null) await previous.dispose();
    try {
      final lenses = state.lenses.isEmpty
          ? await _gateway.lenses()
          : state.lenses;
      if (generation != _generation) return;
      if (lenses.isEmpty) {
        throw const PalmCameraException(PalmCameraFailure.unavailable);
      }
      // Ống kính yêu cầu không có (vd. máy chỉ có cam sau): dùng ống kính có.
      final use = lenses.contains(target) ? target : lenses.first;
      final session = await _gateway.open(use);
      if (generation != _generation) {
        await session.dispose();
        return;
      }
      _open = session;
      state = state.copyWith(
        status: PalmCameraStatus.ready,
        lens: use,
        lenses: lenses,
        session: session,
      );
      _armIdle();
    } on PalmCameraException catch (error) {
      if (generation != _generation) return;
      state = state.copyWith(
        status: switch (error.failure) {
          PalmCameraFailure.denied => PalmCameraStatus.denied,
          PalmCameraFailure.unavailable => PalmCameraStatus.unavailable,
          PalmCameraFailure.failed => PalmCameraStatus.failed,
        },
        clearSession: true,
      );
    } on Object {
      if (generation != _generation) return;
      state = state.copyWith(
        status: PalmCameraStatus.failed,
        clearSession: true,
      );
    }
  }

  /// Đóng camera tạm thời (ẩn app, để yên lâu).
  Future<void> pause() async {
    final status = state.status;
    if (status != PalmCameraStatus.ready &&
        status != PalmCameraStatus.starting) {
      return;
    }
    _generation++;
    _idle?.cancel();
    _cancelShot();
    final session = _open;
    _open = null;
    state = state.copyWith(
      status: PalmCameraStatus.paused,
      torchOn: false,
      counting: false,
      capturing: false,
      clearSession: true,
    );
    await session?.dispose();
  }

  Future<void> resume() async {
    if (state.status == PalmCameraStatus.paused) await start();
  }

  Future<void> switchLens() async {
    if (!state.ready || !state.canSwitchLens || state.busy) return;
    final next = state.lens == PalmLens.back ? PalmLens.front : PalmLens.back;
    await start(lens: next);
  }

  Future<void> toggleTorch() async {
    final session = state.session;
    if (session == null || state.busy) return;
    touch();
    final want = !state.torchOn;
    final worked = await session.setTorch(on: want);
    if (worked && ref.mounted && identical(session, state.session)) {
      state = state.copyWith(torchOn: want);
    }
  }

  void toggleFlip() {
    touch();
    state = state.copyWith(flipped: !state.flipped);
  }

  Future<void> focusAt(Offset point) async {
    touch();
    await state.session?.focusAt(point);
  }

  /// Mọi chạm của người dùng: kéo dài thời gian chờ trước khi tự đóng camera.
  void touch() {
    if (state.ready && !state.busy) _armIdle();
  }

  void _armIdle() {
    _idle?.cancel();
    _idle = Timer(idleTimeout, () {
      if (ref.mounted) unawaited(pause());
    });
  }

  /// Đếm [countdown] rồi chụp. Trả đường dẫn ảnh, hoặc `null` nếu bị huỷ
  /// (thoát màn, ẩn app) hoặc chụp lỗi.
  Future<String?> shoot() {
    final session = state.session;
    if (session == null || !state.ready || state.busy) {
      return Future.value(null);
    }
    _idle?.cancel();
    final shot = _shot = Completer<String?>();
    state = state.copyWith(counting: true);
    _shutter = Timer(countdown, () async {
      if (!ref.mounted || shot.isCompleted) return;
      state = state.copyWith(counting: false, capturing: true);
      try {
        unawaited(HapticFeedback.mediumImpact());
        final path = await session.capture();
        if (!shot.isCompleted) shot.complete(path);
      } on Object {
        if (!shot.isCompleted) shot.complete(null);
        if (ref.mounted) {
          state = state.copyWith(status: PalmCameraStatus.failed);
        }
      } finally {
        if (ref.mounted) state = state.copyWith(capturing: false);
      }
    });
    return shot.future;
  }

  void _cancelShot() {
    _shutter?.cancel();
    final shot = _shot;
    if (shot != null && !shot.isCompleted) shot.complete(null);
  }

  /// Huỷ lần đếm đang chạy (người dùng bấm nút chụp lần nữa).
  void cancelCountdown() {
    if (!state.counting) return;
    _cancelShot();
    state = state.copyWith(counting: false);
    _armIdle();
  }
}

final palmCameraProvider =
    NotifierProvider.autoDispose<PalmCameraController, PalmCameraState>(
      PalmCameraController.new,
    );
