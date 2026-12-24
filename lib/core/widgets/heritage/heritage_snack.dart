import 'package:flutter/material.dart';

import '../../theme/heritage_tokens.dart';

/// Thông báo ngắn, kiểu v15 (nền mực, chữ ngà), thay cho SnackBar mặc định.
/// [actionLabel] + [onAction] thêm một nút chữ vàng bên phải (vd. "NẠP XU").
void showHeritageSnack(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF2A1410),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: HeritageColors.gold),
        ),
        action: actionLabel == null || onAction == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: HeritageColors.goldHighlight,
                onPressed: onAction,
              ),
        content: Text(
          message,
          style: HeritageText.sans(
            size: 12,
            weight: 500,
            color: HeritageColors.silkIvory,
          ),
        ),
      ),
    );
}

void showComingSoon(BuildContext context, String feature) =>
    showHeritageSnack(context, '$feature sẽ ra mắt trong bản cập nhật tới.');
