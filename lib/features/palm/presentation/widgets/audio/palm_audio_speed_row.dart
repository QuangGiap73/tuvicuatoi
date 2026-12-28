import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../state/palm_audio_state.dart';

String palmSpeedLabel(double speed) => "${speed}x";

/// 0.8x · 1.0x · 1.25x · 1.5x.
class PalmAudioSpeedRow extends StatelessWidget {
  const PalmAudioSpeedRow({
    required this.speed,
    required this.onSelect,
    super.key,
  });

  final double speed;
  final ValueChanged<double> onSelect;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (final s in PalmAudioState.speeds)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Semantics(
            button: true,
            selected: s == speed,
            label: 'Tốc độ ${palmSpeedLabel(s)}',
            child: GestureDetector(
              onTap: () => onSelect(s),
              behavior: HitTestBehavior.opaque,
              child: Container(
                constraints: const BoxConstraints(minWidth: 58, minHeight: 36),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: s == speed
                      ? HeritageColors.ritualGold
                      : const Color(0x14F0D388),
                  border: Border.all(
                    color: s == speed
                        ? HeritageColors.ritualGoldSoft
                        : const Color(0x44F0D388),
                  ),
                ),
                child: Text(
                  palmSpeedLabel(s),
                  style: HeritageText.sans(
                    size: 11.5,
                    weight: 700,
                    color: s == speed
                        ? HeritageColors.onGold
                        : HeritageColors.ritualGoldSoft,
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
