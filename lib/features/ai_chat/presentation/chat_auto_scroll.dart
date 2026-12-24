import 'package:flutter/widgets.dart';

/// Cuộn của màn chat: xuống cuối khi người dùng gửi câu hỏi hoặc vừa tải xong
/// lịch sử, và hé phần đầu câu trả lời khi AI bắt đầu trả lời (không kéo đầu
/// thẻ dài qua mép trên).
class ChatAutoScroll {
  ChatAutoScroll(this.controller);

  final ScrollController controller;

  /// Cuộn mượt xuống cuối sau khung hình hiện tại (khi gửi câu hỏi).
  void animateToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!controller.hasClients) return;
      controller.animateTo(
        controller.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    });
  }

  /// Nhảy ngay xuống cuối sau khung hình hiện tại (mở màn, vừa tải lịch sử).
  ///
  /// Danh sách dựng lười nên độ dài cuối cùng chỉ được biết dần: nhảy lần hai
  /// để bù phần ước lượng lệch, rồi dừng (không lặp vô hạn).
  void jumpToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_jump()) return;
      WidgetsBinding.instance.addPostFrameCallback((_) => _jump());
    });
  }

  bool _jump() {
    if (!controller.hasClients) return false;
    final position = controller.position;
    if (position.pixels == position.maxScrollExtent) return false;
    position.jumpTo(position.maxScrollExtent);
    return true;
  }

  void revealAnswerStart() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!controller.hasClients) return;
      final position = controller.position;
      position.jumpTo(
        (position.pixels + 92).clamp(
          position.minScrollExtent,
          position.maxScrollExtent,
        ),
      );
    });
  }
}
