import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/palm_reading.dart';
import 'palm_section_card.dart';

/// Vận trình theo giai đoạn đời người (tiền vận · trung vận · hậu vận).
class PalmPhasesSection extends StatelessWidget {
  const PalmPhasesSection({required this.phases, super.key});

  final List<PalmPhase> phases;

  @override
  Widget build(BuildContext context) => PalmSection(
    title: 'Vận Trình Đời Người',
    child: PalmItemCard(
      child: Column(
        children: [
          for (var i = 0; i < phases.length; i++)
            _Step(phase: phases[i], last: i == phases.length - 1),
        ],
      ),
    ),
  );
}

class _Step extends StatelessWidget {
  const _Step({required this.phase, required this.last});

  final PalmPhase phase;
  final bool last;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 22,
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 4),
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: HeritageColors.crimson,
                  border: Border.all(color: HeritageColors.gold, width: 2),
                ),
              ),
              if (!last)
                const Expanded(
                  child: VerticalDivider(
                    width: 2,
                    thickness: 1.5,
                    color: Color(0x66C9A35B),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(phase.name, style: palmTitleStyle()),
                if (phase.focus.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    phase.focus,
                    style: palmBodyStyle().copyWith(
                      fontWeight: FontWeight.w700,
                      color: HeritageColors.ink,
                    ),
                  ),
                ],
                if (phase.message.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(phase.message, style: palmBodyStyle()),
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
