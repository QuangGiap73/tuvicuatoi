import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/login_required_dialog.dart';
import 'app_router.dart';
import 'auth_route_policy.dart';

/// Mở [destination] nếu đã đăng nhập; chưa thì hỏi đăng nhập rồi quay lại đúng
/// [destination] sau khi đăng nhập xong.
Future<void> openProtectedRoute(
  BuildContext context,
  WidgetRef ref, {
  required String destination,
  required IconData icon,
  required String message,
}) async {
  if (ref.read(authControllerProvider).asData?.value != null) {
    context.push(destination);
    return;
  }
  final shouldLogin = await showLoginRequiredDialog(
    context,
    icon: icon,
    message: message,
  );
  if (shouldLogin == true && context.mounted) {
    context.push(AuthRoutePolicy.loginLocation(destination));
  }
}

/// Mở AI Chat (cần đăng nhập), có thể kèm câu hỏi gợi ý.
Future<void> openAiChat(
  BuildContext context,
  WidgetRef ref, {
  String? prompt,
}) => openProtectedRoute(
  context,
  ref,
  destination: prompt == null || prompt.trim().isEmpty
      ? AppRoute.chat
      : '${AppRoute.chat}?prompt=${Uri.encodeQueryComponent(prompt)}',
  icon: Icons.chat_bubble_outline_rounded,
  message:
      'Đăng nhập để hỏi Tử Vi AI, sử dụng lá số cá nhân và lưu lại lịch sử trò chuyện.',
);
