import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';

/// Đầu mỗi bước: nhãn "BƯỚC n", tiêu đề Lora và mô tả ngắn.
class OnboardingStepHeader extends StatelessWidget {
  const OnboardingStepHeader({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(28, 13, 28, 0),
    child: Column(
      children: [
        Text(
          eyebrow,
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 10,
            weight: 700,
            color: HeritageColors.bronze,
            letterSpacing: .8,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: HeritageText.serif(size: 20, height: 1.25),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 11.5,
            color: HeritageColors.inkMuted,
            height: 1.4,
          ),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------- Bước 1 ---
