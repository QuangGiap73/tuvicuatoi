import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Chọn ảnh đính kèm từ thư viện; trả về đường dẫn file hoặc `null` nếu hủy.
/// Ảnh được nén nhẹ để tải lên nhanh, đỡ tốn dữ liệu di động.
typedef SupportImagePicker = Future<String?> Function();

final supportImagePickerProvider = Provider<SupportImagePicker>(
  (_) => () async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1600,
      maxHeight: 1600,
    );
    return file?.path;
  },
);
