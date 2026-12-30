import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'kd_coin_painter.dart';
import 'kd_coin_side.dart';

/// Ảnh vẽ sẵn của hai mặt đồng xu, dùng lúc đồng xu đang bay và lật.
///
/// Một mặt đồng xu có gradient, bóng mờ, hàng chục nét và chữ nên rất tốn nếu
/// phải vẽ lại ở từng khung hình của một lần tung (đo trên máy ảo: chỉ còn ~13
/// khung/giây). Vẽ một lần ra ảnh rồi chỉ lật ảnh thì mỗi khung chỉ còn một lệnh
/// vẽ ảnh cho mỗi đồng xu. Ba đồng xu dùng chung hai ảnh.
///
/// Đồng xu nằm yên vẫn được vẽ nét vector ([KdCoinFace]) để sắc nét nhất; ảnh
/// chỉ dùng trong khoảng ~1 giây bay.
class KdCoinSprites {
  KdCoinSprites._();

  // Chỉ vài kích cỡ khác nhau (đổi cỡ màn hình, xoay máy) nên đặt trần nhỏ.
  static const _maxImages = 8;

  static final Map<(KdCoinSide, int), ui.Image> _images = {};

  // Thiết bị không dựng được ảnh thì thôi, đừng thử lại ở mỗi khung hình.
  static bool _unsupported = false;

  /// Cạnh ảnh (điểm ảnh thật) của đồng xu đường kính [diameter] dp.
  static int pixelsFor(double diameter, double ratio) =>
      (diameter * ratio).round();

  /// Cả hai mặt đã có ảnh ở kích cỡ này chưa.
  static bool isReady(double diameter, double ratio) {
    final pixels = pixelsFor(diameter, ratio);
    return _unsupported ||
        KdCoinSide.values.every((s) => _images.containsKey((s, pixels)));
  }

  /// Dựng sẵn ảnh hai mặt để lần tung đầu tiên không phải chờ.
  static void warmUp(double diameter, double ratio) {
    for (final side in KdCoinSide.values) {
      of(side, diameter, ratio);
    }
  }

  /// Ảnh mặt [side] của đồng xu đường kính [diameter] dp ở tỉ lệ [ratio]; `null`
  /// nếu không dựng được (khi đó nơi gọi vẽ trực tiếp).
  static ui.Image? of(KdCoinSide side, double diameter, double ratio) {
    final pixels = pixelsFor(diameter, ratio);
    if (_unsupported || pixels <= 0) return null;
    final key = (side, pixels);
    final cached = _images[key];
    if (cached != null) return cached;
    try {
      final image = _bake(side, diameter, pixels);
      if (_images.length >= _maxImages) _evictAll();
      return _images[key] = image;
    } on Object {
      _unsupported = true;
      return null;
    }
  }

  static ui.Image _bake(KdCoinSide side, double diameter, int pixels) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(pixels / diameter);
    KdCoinPainter(
      side: side,
      diameter: diameter,
    ).paint(canvas, Size.square(diameter));
    final picture = recorder.endRecording();
    try {
      return picture.toImageSync(pixels, pixels);
    } finally {
      picture.dispose();
    }
  }

  static void _evictAll() {
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
  }

  /// Quên hết ảnh đã dựng và trạng thái "không hỗ trợ" (chỉ cho test).
  @visibleForTesting
  static void reset({bool unsupported = false}) {
    _evictAll();
    _unsupported = unsupported;
  }
}
