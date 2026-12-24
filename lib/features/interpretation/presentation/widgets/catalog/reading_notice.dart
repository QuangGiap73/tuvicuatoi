import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';

/// Thẻ thông báo của mục lục: đang tải, lỗi, chưa lưu, trống.
class ReadingNotice extends StatelessWidget {
  const ReadingNotice({
    required this.title,
    this.message,
    this.action,
    this.onAction,
    this.loading = false,
    super.key,
  });

  final String title;
  final String? message;
  final String? action;
  final VoidCallback? onAction;
  final bool loading;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.cardCompact,
    fillWidth: true,
    padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (loading) ...[
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: HeritageColors.crimson,
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          title,
          textAlign: TextAlign.center,
          style: HeritageText.serif(size: 13.5, color: HeritageColors.crimson),
        ),
        if (message != null && message!.trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            message!,
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 11,
              weight: 400,
              color: HeritageColors.inkLabel,
              height: 1.5,
            ),
          ),
        ],
        if (action != null) ...[
          const SizedBox(height: 12),
          HeritageCapsButton(
            label: action!,
            size: HeritageCapsSize.pill,
            fontSize: 11,
            onPressed: onAction,
          ),
        ],
      ],
    ),
  );
}
