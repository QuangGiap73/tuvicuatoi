import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';

/// Thanh tiến độ 3 vạch: vạch đã qua tô gradient đỏ son → vàng đồng.
class OnboardingProgressBar extends StatelessWidget {
  const OnboardingProgressBar({required this.step, this.total = 3, super.key});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Bước $step trên $total',
    child: Row(
      children: [
        for (var i = 1; i <= total; i++) ...[
          if (i > 1) const SizedBox(width: 6),
          Expanded(
            child: SizedBox(
              height: 6,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: HeritageColors.gold.withValues(alpha: .28),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: AnimatedOpacity(
                      opacity: i <= step ? 1 : 0,
                      duration: const Duration(milliseconds: 280),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              HeritageColors.crimson,
                              HeritageColors.gold,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
