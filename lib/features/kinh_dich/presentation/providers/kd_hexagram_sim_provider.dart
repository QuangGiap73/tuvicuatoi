import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Các hào đang bật "động" khi giả lập một quẻ ở màn chi tiết (1..6). Mỗi quẻ
/// một trạng thái riêng, mất khi rời màn.
class KdHexagramSimController extends Notifier<Set<int>> {
  KdHexagramSimController(this.hexagramId);

  final int hexagramId;

  @override
  Set<int> build() => const {};

  void toggle(int line) {
    if (line < 1 || line > 6) return;
    state = state.contains(line)
        ? ({...state}..remove(line))
        : {...state, line};
  }

  void clear() {
    if (state.isNotEmpty) state = const {};
  }
}

final kdHexagramSimProvider = NotifierProvider.autoDispose
    .family<KdHexagramSimController, Set<int>, int>(
      KdHexagramSimController.new,
    );
