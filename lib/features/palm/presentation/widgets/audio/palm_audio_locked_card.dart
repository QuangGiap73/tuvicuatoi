import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';

/// Thẻ báo giọng đọc chưa mở quyền nghe, kèm hai đường mở khóa.
class PalmAudioLockedCard extends StatelessWidget {
  const PalmAudioLockedCard({
    required this.message,
    required this.onUnlock,
    required this.onShare,
    super.key,
  });

  final String? message;
  final VoidCallback onUnlock;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.cardDarkTile,
    shadow: false,
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        const Icon(
          Icons.lock_outline_rounded,
          color: HeritageColors.ritualGoldSoft,
          size: 26,
        ),
        const SizedBox(height: 8),
        Text(
          'Giọng đọc chưa được mở khóa',
          textAlign: TextAlign.center,
          style: HeritageText.serif(
            size: 15,
            weight: 700,
            color: HeritageColors.ritualTitle,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          message ??
              'Mở khóa trọn bộ hoặc chia sẻ để nghe 16 hồi bằng giọng đọc AI.',
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 12,
            height: 1.5,
            color: HeritageColors.ritualText,
          ),
        ),
        const SizedBox(height: 14),
        HeritageCapsButton(
          label: 'MỞ KHÓA TRỌN BỘ',
          expand: true,
          onPressed: onUnlock,
        ),
        const SizedBox(height: 8),
        HeritageCapsButton(
          label: 'CHIA SẺ ĐỂ MỞ KHÓA',
          tone: HeritageTone.gold,
          expand: true,
          onPressed: onShare,
        ),
      ],
    ),
  );
}
