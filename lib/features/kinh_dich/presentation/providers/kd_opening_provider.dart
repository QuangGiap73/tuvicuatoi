import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mã lá quẻ đang được mở từ Sổ Quẻ (chờ tải chi tiết). Chặn bấm đúp và cho
/// thẻ hiện trạng thái đang mở.
class KdOpeningController extends Notifier<String?> {
  @override
  String? build() => null;

  bool begin(String id) {
    if (state != null) return false;
    state = id;
    return true;
  }

  void end() => state = null;
}

final kdOpeningProvider = NotifierProvider<KdOpeningController, String?>(
  KdOpeningController.new,
);
