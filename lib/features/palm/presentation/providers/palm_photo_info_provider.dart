import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/palm_photo_info.dart';

/// Đọc kích thước thật của ảnh (chỉ đọc phần đầu tệp, không giải mã cả ảnh).
/// Trả `null` nếu không đọc được: màn xem lại chỉ ẩn nhãn kích thước.
final palmPhotoInfoProvider = FutureProvider.autoDispose
    .family<PalmPhotoInfo?, String>((ref, path) async {
      ui.ImmutableBuffer? buffer;
      ui.ImageDescriptor? descriptor;
      try {
        final file = File(path);
        buffer = await ui.ImmutableBuffer.fromUint8List(
          await file.readAsBytes(),
        );
        final bytes = buffer.length;
        descriptor = await ui.ImageDescriptor.encoded(buffer);
        return PalmPhotoInfo(
          width: descriptor.width,
          height: descriptor.height,
          bytes: bytes,
        );
      } on Object {
        return null;
      } finally {
        descriptor?.dispose();
        buffer?.dispose();
      }
    });
