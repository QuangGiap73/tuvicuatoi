import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Số bảng/hộp thoại đang mở mà nút AI nổi không được che lên (vd. bảng
/// "Soi cung" có nút ở sát đáy). Đếm thay vì cờ bool để hai nơi cùng mượn
/// không giẫm lên nhau.
class AiChatLauncherSuppression extends Notifier<int> {
  @override
  int build() => 0;

  void acquire() => state = state + 1;

  void release() {
    if (state > 0) state = state - 1;
  }
}

final aiChatLauncherSuppressionProvider =
    NotifierProvider<AiChatLauncherSuppression, int>(
      AiChatLauncherSuppression.new,
    );
