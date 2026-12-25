import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';

/// Danh sách thẻ trống tĩnh dùng làm khung xương lúc tải.
class OrderSkeletonList extends StatelessWidget {
  const OrderSkeletonList({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < count; i++) ...[
        const _Card(),
        if (i < count - 1) const SizedBox(height: 12),
      ],
    ],
  );
}

class _Card extends StatelessWidget {
  const _Card();

  @override
  Widget build(BuildContext context) {
    final fill = HeritageColors.gold.withValues(alpha: .28);
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
    return HeritageFrame(
      style: HeritageFrameStyle.cardCompact,
      fillWidth: true,
      shadow: false,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [bar(140, 10), const SizedBox(height: 8), bar(96, 8)],
            ),
          ),
          bar(54, 10),
        ],
      ),
    );
  }
}
