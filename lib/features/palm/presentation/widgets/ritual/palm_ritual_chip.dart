import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';

/// Ô nhãn nhỏ trên nền tối (kích thước ảnh, mẹo chụp...).
class PalmRitualChip extends StatelessWidget {
  const PalmRitualChip(
    this.text, {
    this.color = HeritageColors.ritualGoldSoft,
    this.icon,
    this.maxLines = 1,
    super.key,
  });

  final String text;
  final Color color;
  final IconData? icon;

  /// Số dòng tối đa; chú thích dài ở màn hẹp cần 2 dòng thay vì bị cắt.
  final int maxLines;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.cardDarkTile,
    shadow: false,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: HeritageText.sans(size: 10, weight: 600, color: color),
          ),
        ),
      ],
    ),
  );
}
