import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/palm_reading.dart';
import 'palm_section_card.dart';

/// Lời khuyên tu dưỡng theo từng mặt, và câu trích kết bài.
class PalmAdvicesSection extends StatelessWidget {
  const PalmAdvicesSection({
    required this.advices,
    required this.quote,
    super.key,
  });

  final List<PalmAdvice> advices;
  final String quote;

  @override
  Widget build(BuildContext context) => PalmSection(
    title: 'Lời Khuyên Tu Dưỡng',
    child: Column(
      children: [
        for (final advice in advices) ...[
          PalmItemCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(advice.aspect, style: palmTitleStyle()),
                if (advice.observation.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(advice.observation, style: palmBodyStyle()),
                ],
                if (advice.advice.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    advice.advice,
                    style: palmBodyStyle().copyWith(
                      fontWeight: FontWeight.w600,
                      color: HeritageColors.ink,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (quote.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Text(
              '“$quote”',
              textAlign: TextAlign.center,
              style: HeritageText.serif(
                size: 13.5,
                weight: 500,
                color: HeritageColors.crimson,
                height: 1.6,
              ),
            ),
          ),
      ],
    ),
  );
}
