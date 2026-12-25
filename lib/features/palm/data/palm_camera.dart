import 'package:flutter/widgets.dart';

/// Ống kính dùng để chụp bàn tay.
enum PalmLens {
  back('Cam sau'),
  front('Cam trước');

  const PalmLens(this.label);

  final String label;
}

enum PalmCameraFailure {
  /// Người dùng từ chối (hoặc hệ thống chặn) quyền camera.
  denied,

  /// Máy không có camera dùng được.
  unavailable,

  /// Camera lỗi khi mở/chụp.
  failed,
}

class PalmCameraException implements Exception {
  const PalmCameraException(this.failure);

  final PalmCameraFailure failure;

  @override
  String toString() => 'PalmCameraException($failure)';
}

/// Một phiên camera đang mở. Phải [dispose] khi không dùng: camera mở lâu là
/// nguyên nhân chính khiến máy nóng và hao pin.
abstract interface class PalmCameraSession {
  /// Tỉ lệ rộng/cao của hình xem trước ở chiều dọc.
  double get aspectRatio;

  Widget buildPreview();

  /// Chụp một ảnh, trả đường dẫn tệp tạm.
  Future<String> capture();

  /// Bật/tắt đèn pin. Trả `false` nếu máy/ống kính này không có đèn.
  Future<bool> setTorch({required bool on});

  /// Lấy nét và đo sáng tại điểm chạm ([point] trong khoảng 0–1).
  Future<void> focusAt(Offset point);

  Future<void> dispose();
}

/// Cửa vào camera. Tách khỏi gói `camera` để test không cần máy thật.
abstract interface class PalmCameraGateway {
  /// Các ống kính máy có.
  Future<Set<PalmLens>> lenses();

  /// Mở camera. Ném [PalmCameraException] khi không mở được.
  Future<PalmCameraSession> open(PalmLens lens);
}
