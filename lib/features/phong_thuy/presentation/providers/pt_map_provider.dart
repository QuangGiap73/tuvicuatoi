import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ô đang xem chi tiết trên bản đồ 9 góc (tên cung). `null` = chưa chạm ô nào,
/// xem cung mặt tiền. Rời phần Bản Đồ thì bỏ.
class PtMapSelectionController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String palace) {
    if (state != palace) state = palace;
  }
}

final ptMapSelectionProvider =
    NotifierProvider.autoDispose<PtMapSelectionController, String?>(
      PtMapSelectionController.new,
    );
