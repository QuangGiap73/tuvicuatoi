import 'package:flutter/foundation.dart';

import '../data/palm_photo_picker.dart';

/// Ảnh bàn tay đang chuẩn bị gửi đi (trước bước phân tích).
@immutable
class PalmDraftState {
  const PalmDraftState({
    this.photoPath,
    this.picking = false,
    this.source,
    this.ownsFile = false,
  });

  /// Đường dẫn ảnh đã thu nhỏ trong bộ nhớ tạm của ứng dụng.
  final String? photoPath;

  /// Đang mở camera/thư viện: chặn bấm lần hai.
  final bool picking;

  /// Ảnh đến từ camera hay thư viện (để "Chụp lại" quay về đúng nơi).
  final PalmPhotoSource? source;

  /// Tệp do chính app tạo (chụp trong app) nên được xoá khi bỏ ảnh. Ảnh chọn từ
  /// thư viện không bao giờ bị xoá.
  final bool ownsFile;

  PalmDraftState copyWith({
    String? photoPath,
    bool clearPhoto = false,
    bool? picking,
    PalmPhotoSource? source,
    bool? ownsFile,
  }) => PalmDraftState(
    photoPath: clearPhoto ? null : photoPath ?? this.photoPath,
    picking: picking ?? this.picking,
    source: clearPhoto ? null : source ?? this.source,
    ownsFile: clearPhoto ? false : ownsFile ?? this.ownsFile,
  );
}
