import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'kd_interpret_provider.dart';
import 'kd_result_provider.dart';

/// Ba tab của lá quẻ (KD-02). Thứ tự = thứ tự hiện trên thanh tab.
enum KdResultTab {
  reading('Lời quẻ'),
  board('Lục Hào'),
  ai('Luận giải');

  const KdResultTab(this.label);

  final String label;
}

/// Tab đang xem. Mở lá quẻ khác thì về "Lời quẻ" (lá quẻ mở từ Sổ Quẻ kèm bài
/// luận có sẵn thì vào thẳng "Luận giải AI" để đọc lại). Bấm luận giải (yêu cầu bắt
/// đầu chạy) thì tự sang tab "Luận giải AI" để người dùng thấy bài đang viết;
/// đổi tab khi đang chạy không ảnh hưởng yêu cầu (trạng thái nằm ở
/// [kdInterpretProvider], không ở tab).
class KdResultTabController extends Notifier<KdResultTab> {
  @override
  KdResultTab build() {
    ref
      ..watch(kdResultProvider.select((r) => r?.serial))
      ..listen(kdInterpretProvider.select((s) => s.running), (previous, next) {
        if (next && previous != true) state = KdResultTab.ai;
      });
    final saved = ref.read(kdResultProvider)?.interpretation ?? '';
    return saved.trim().isEmpty ? KdResultTab.reading : KdResultTab.ai;
  }

  void select(KdResultTab tab) => state = tab;
}

final kdResultTabProvider =
    NotifierProvider.autoDispose<KdResultTabController, KdResultTab>(
      KdResultTabController.new,
    );
