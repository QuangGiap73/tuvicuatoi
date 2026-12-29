import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'kd_result_provider.dart';

/// Bảng Lục Hào đang xem quẻ nào. Quẻ hỗ không nằm ở đây: nó thuộc cách đọc
/// Mai Hoa nên ở tab "Lời quẻ".
enum KdBoardView {
  chu('Quẻ chủ'),
  bian('Quẻ biến');

  const KdBoardView(this.label);

  final String label;
}

/// Công tắc Quẻ chủ / Quẻ biến của tab Lục Hào. Giữ khi đổi tab (không autoDispose
/// vì tab Lục Hào bị gỡ khỏi cây khi sang tab khác); mở lá quẻ khác thì về quẻ chủ.
class KdBoardViewController extends Notifier<KdBoardView> {
  @override
  KdBoardView build() {
    ref.watch(kdResultProvider.select((r) => r?.serial));
    return KdBoardView.chu;
  }

  void select(KdBoardView view) => state = view;
}

final kdBoardViewProvider =
    NotifierProvider<KdBoardViewController, KdBoardView>(
      KdBoardViewController.new,
    );

/// Khối "Chi tiết lập quẻ" (giờ, Tứ Trụ, tiết khí…) đang mở hay gập. Đầu lá
/// quẻ có mặt ở cả ba tab nên trạng thái nằm ở đây để đổi tab không gập lại.
class KdDetailOpenController extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(kdResultProvider.select((r) => r?.serial));
    return false;
  }

  void toggle() => state = !state;
}

final kdDetailOpenProvider = NotifierProvider<KdDetailOpenController, bool>(
  KdDetailOpenController.new,
);
