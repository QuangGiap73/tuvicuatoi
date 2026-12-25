import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/palm_reading.dart';
import 'palm_section_card.dart';

/// Các gò trên lòng bàn tay (Kim Tinh, Hỏa Tinh...) và cách tu dưỡng.
class PalmMountsSection extends StatelessWidget {
  const PalmMountsSection({required this.mounts, super.key});

  final List<PalmMount> mounts;

  @override
  Widget build(BuildContext context) => PalmSection(
    title: 'Các Gò Trên Bàn Tay',
    child: Column(
      children: [
        for (final mount in mounts) ...[
          PalmItemCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(mount.name, style: palmTitleStyle())),
                    if (mount.element.isNotEmpty)
                      Text(
                        'HÀNH ${mount.element.toUpperCase()}',
                        style: palmLabelStyle(),
                      ),
                  ],
                ),
                if (mount.meaning.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(mount.meaning, style: palmBodyStyle()),
                ],
                if (mount.cultivation.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text.rich(
                    TextSpan(
                      style: palmBodyStyle(),
                      children: [
                        TextSpan(
                          text: 'Tu dưỡng: ',
                          style: palmBodyStyle().copyWith(
                            fontWeight: FontWeight.w700,
                            color: HeritageColors.ink,
                          ),
                        ),
                        TextSpan(text: mount.cultivation),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (mount != mounts.last) const SizedBox(height: 10),
        ],
      ],
    ),
  );
}
