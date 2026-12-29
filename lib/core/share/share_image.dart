import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Chụp một khung vẽ thành ảnh PNG. Chạy ở luồng giao diện nhưng phần mã hóa
/// do engine làm ngoài luồng; gọi sau khi khung đã vẽ xong.
Future<Uint8List?> capturePng(
  RenderRepaintBoundary boundary, {
  double pixelRatio = 3,
}) async {
  final image = await boundary.toImage(pixelRatio: pixelRatio);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// Mở bảng chia sẻ của hệ điều hành với một ảnh PNG. Là provider để test thay
/// bằng bản giả: test không bao giờ mở bảng chia sẻ thật.
final shareImageProvider =
    Provider<Future<void> Function(Uint8List png, String fileName)>(
      (ref) => (png, fileName) async {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(png, flush: true);
        await SharePlus.instance.share(
          ShareParams(files: [XFile(file.path, mimeType: 'image/png')]),
        );
      },
    );
