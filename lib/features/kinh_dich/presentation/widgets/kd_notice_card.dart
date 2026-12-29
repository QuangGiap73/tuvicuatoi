import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';

/// Thẻ thông báo giữa trang: tiêu đề, lời giải thích và (tùy chọn) một nút.
/// Dùng cho trạng thái trống, cần đăng nhập, lỗi tải.
class KdNoticeCard extends StatelessWidget {
  const KdNoticeCard({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    fillWidth: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: HeritageText.serif(size: 16, color: HeritageColors.crimson),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 13,
            color: HeritageColors.inkLabel,
            height: 1.5,
          ),
        ),
        if (actionLabel != null) ...[
          const SizedBox(height: 14),
          HeritageCapsButton(
            label: actionLabel!,
            expand: true,
            onPressed: onAction,
          ),
        ],
      ],
    ),
  );
}
