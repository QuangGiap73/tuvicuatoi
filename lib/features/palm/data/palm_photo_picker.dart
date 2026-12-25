import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../domain/palm_error.dart';
import '../domain/palm_photo_policy.dart';

enum PalmPhotoSource { camera, gallery }

/// Chọn ảnh bàn tay. Tách thành giao diện để test không mở camera thật.
abstract interface class PalmPhotoPicker {
  /// Đường dẫn ảnh đã thu nhỏ và nén; `null` nếu người dùng đóng bộ chọn.
  /// Ném [PalmException] khi thiếu quyền camera/ảnh.
  Future<String?> pick(PalmPhotoSource source);
}

class ImagePickerPalmPhotoPicker implements PalmPhotoPicker {
  ImagePickerPalmPhotoPicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> pick(PalmPhotoSource source) async {
    try {
      // Thu nhỏ và nén ngay khi chọn: ảnh gửi đi nhẹ, không phải xử lý lại.
      final file = await _picker.pickImage(
        source: source == PalmPhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: PalmPhotoPolicy.maxDimension,
        maxHeight: PalmPhotoPolicy.maxDimension,
        imageQuality: PalmPhotoPolicy.quality,
        preferredCameraDevice: CameraDevice.rear,
        requestFullMetadata: false,
      );
      return file?.path;
    } on PlatformException catch (error) {
      if (error.code.contains('access_denied') ||
          error.code.contains('permission')) {
        throw PalmException.of(PalmErrorKind.permissionDenied);
      }
      throw PalmException.of(PalmErrorKind.unknown);
    }
  }
}

final palmPhotoPickerProvider = Provider<PalmPhotoPicker>(
  (_) => ImagePickerPalmPhotoPicker(),
);
