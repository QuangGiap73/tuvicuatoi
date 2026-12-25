import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'palm_camera.dart';

/// Camera thật, dùng gói `camera`.
///
/// Chọn mức phân giải `high` (~1280×720): đủ nét cho đường chỉ tay, khớp cỡ ảnh
/// gửi đi, và nhẹ hơn nhiều so với `max` (đỡ nóng máy, ảnh nhỏ nên tải nhanh).
/// Không dùng luồng ảnh liên tục: chỉ có hình xem trước và một lần chụp.
class CameraPalmGateway implements PalmCameraGateway {
  const CameraPalmGateway();

  static const _denied = {
    'CameraAccessDenied',
    'CameraAccessDeniedWithoutPrompt',
    'CameraAccessRestricted',
  };

  static PalmCameraException _map(CameraException error) => PalmCameraException(
    _denied.contains(error.code)
        ? PalmCameraFailure.denied
        : PalmCameraFailure.failed,
  );

  Future<List<CameraDescription>> _cameras() async {
    try {
      return await availableCameras();
    } on CameraException catch (error) {
      throw _map(error);
    }
  }

  static CameraLensDirection _direction(PalmLens lens) => lens == PalmLens.back
      ? CameraLensDirection.back
      : CameraLensDirection.front;

  @override
  Future<Set<PalmLens>> lenses() async {
    final cameras = await _cameras();
    return {
      for (final lens in PalmLens.values)
        if (cameras.any((c) => c.lensDirection == _direction(lens))) lens,
    };
  }

  @override
  Future<PalmCameraSession> open(PalmLens lens) async {
    final cameras = await _cameras();
    final description = cameras
        .where((c) => c.lensDirection == _direction(lens))
        .firstOrNull;
    if (description == null) {
      throw const PalmCameraException(PalmCameraFailure.unavailable);
    }
    final controller = CameraController(
      description,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    try {
      await controller.initialize();
      // Khoá hướng dọc: ảnh luôn đứng dù người dùng xoay máy khi chụp.
      await controller
          .lockCaptureOrientation(DeviceOrientation.portraitUp)
          .catchError((Object _) {});
    } on CameraException catch (error) {
      await controller.dispose();
      throw _map(error);
    }
    return _CameraSession(controller);
  }
}

class _CameraSession implements PalmCameraSession {
  _CameraSession(this._controller);

  final CameraController _controller;
  bool _disposed = false;

  @override
  double get aspectRatio {
    final ratio = _controller.value.aspectRatio;
    if (ratio <= 0) return 3 / 4;
    // Máy báo cỡ ngang (rộng > cao); màn đang dọc nên đảo lại.
    return ratio > 1 ? 1 / ratio : ratio;
  }

  @override
  Widget buildPreview() => CameraPreview(_controller);

  @override
  Future<String> capture() async {
    try {
      final file = await _controller.takePicture();
      return file.path;
    } on CameraException catch (error) {
      throw CameraPalmGateway._map(error);
    }
  }

  @override
  Future<bool> setTorch({required bool on}) async {
    try {
      await _controller.setFlashMode(on ? FlashMode.torch : FlashMode.off);
      return true;
    } on CameraException {
      return false;
    }
  }

  @override
  Future<void> focusAt(Offset point) async {
    try {
      await _controller.setFocusPoint(point);
      await _controller.setExposurePoint(point);
    } on CameraException {
      // Máy không hỗ trợ lấy nét theo điểm: bỏ qua, vẫn tự lấy nét liên tục.
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    try {
      // Tắt đèn pin trước: đèn bật mà thoát màn là hao pin và nóng máy.
      await _controller.setFlashMode(FlashMode.off);
    } on Object {
      // Đang đóng, không cần báo lỗi.
    }
    await _controller.dispose();
  }
}

final palmCameraGatewayProvider = Provider<PalmCameraGateway>(
  (ref) => const CameraPalmGateway(),
);
