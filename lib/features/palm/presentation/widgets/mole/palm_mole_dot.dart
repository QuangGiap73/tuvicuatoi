import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/palm_mole.dart';

/// Chấm tròn đánh dấu một nốt ruồi: màu theo sắc độ, số thứ tự ở giữa.
class PalmMoleDot extends StatelessWidget {
  const PalmMoleDot({
    required this.number,
    required this.tone,
    this.selected = false,
    this.diameter = 28,
    super.key,
  });

  final int number;
  final PalmMoleTone tone;
  final bool selected;
  final double diameter;

  @override
  Widget build(BuildContext context) => Container(
    width: diameter,
    height: diameter,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: tone.color,
      border: Border.all(
        color: selected ? HeritageColors.ritualGoldSoft : Colors.white,
        width: selected ? 3 : 1.6,
      ),
      boxShadow: [
        BoxShadow(
          color: selected ? const Color(0xAAF0D388) : const Color(0x99000000),
          blurRadius: selected ? 10 : 5,
        ),
      ],
    ),
    child: Text(
      '$number',
      style: TextStyle(
        fontFamily: HeritageText.sansFamily,
        fontSize: diameter * .42,
        fontWeight: FontWeight.w800,
        color: Colors.white,
        height: 1,
      ),
    ),
  );
}
