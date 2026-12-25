import 'palm_error.dart';

/// Quy tắc ảnh bàn tay gửi lên máy chủ.
abstract final class PalmPhotoPolicy {
  /// Cạnh dài tối đa (px) khi chọn ảnh: đủ nét để thấy đường chỉ tay, nhẹ để
  /// tải nhanh, đỡ nóng máy. Ảnh mẫu của bản web chỉ cỡ 454×675.
  static const maxDimension = 1280.0;

  /// Chất lượng nén JPEG (0–100).
  static const quality = 85;

  /// Máy chủ từ chối ảnh lớn hơn 15MB.
  static const maxBytes = 15 * 1024 * 1024;

  static const allowedExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'heic',
    'heif',
  };

  /// `null` nếu ảnh hợp lệ; ngược lại là loại lỗi để báo người dùng.
  static PalmErrorKind? check({required String path, required int bytes}) {
    final dot = path.lastIndexOf('.');
    final extension = dot < 0 ? '' : path.substring(dot + 1).toLowerCase();
    // Ảnh không có đuôi (một số trình chọn ảnh) vẫn cho qua: máy chủ kiểm tra.
    if (extension.isNotEmpty && !allowedExtensions.contains(extension)) {
      return PalmErrorKind.unsupportedFormat;
    }
    if (bytes > maxBytes) return PalmErrorKind.fileTooLarge;
    return null;
  }
}
