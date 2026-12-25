import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_background.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';

/// Khối phụ của màn kết quả: tiêu đề mục + thẻ lụa ngà đựng nội dung.
class PalmSection extends StatelessWidget {
  const PalmSection({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 26, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeritageSectionTitle(title),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );
}

/// Thẻ lụa ngà nhỏ dùng cho từng mục trong khối.
class PalmItemCard extends StatelessWidget {
  const PalmItemCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.cardCompact,
    fillWidth: true,
    padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
    child: child,
  );
}

TextStyle palmLabelStyle() => HeritageText.sans(
  size: 10,
  weight: 700,
  color: HeritageColors.bronze,
  letterSpacing: .8,
);

TextStyle palmTitleStyle() =>
    HeritageText.serif(size: 14, color: HeritageColors.crimson, height: 1.35);

TextStyle palmBodyStyle() =>
    HeritageText.sans(size: 12, color: HeritageColors.inkLabel, height: 1.55);
