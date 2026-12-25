import 'package:flutter/foundation.dart';

/// Thông tin thật của ảnh đã chọn, để người dùng kiểm tra trước khi gửi.
@immutable
class PalmPhotoInfo {
  const PalmPhotoInfo({
    required this.width,
    required this.height,
    required this.bytes,
  });

  /// Cạnh ngắn dưới mức này thì ảnh nhỏ, đường chỉ tay dễ bị mờ. Ảnh mẫu của
  /// bản web (454×675) vẫn phân tích được nên ngưỡng đặt thấp hơn một chút.
  static const smallShortSide = 400;

  final int width;
  final int height;
  final int bytes;

  int get shortSide => width < height ? width : height;

  bool get isSmall => shortSide < smallShortSide;

  /// "1280×960 · 312 KB".
  String get label => '$width×$height · ${_size(bytes)}';

  static String _size(int bytes) => bytes >= 1024 * 1024
      ? '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB'
      : '${(bytes / 1024).round()} KB';

  @override
  bool operator ==(Object other) =>
      other is PalmPhotoInfo &&
      other.width == width &&
      other.height == height &&
      other.bytes == bytes;

  @override
  int get hashCode => Object.hash(width, height, bytes);
}
