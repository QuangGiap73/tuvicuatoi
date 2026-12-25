import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/palm_reading.dart';
import 'palm_section_card.dart';

/// "Tinh hoa" của bàn tay: dáng tay ngũ hành, tướng quý, vận trình...
class PalmEssenceSection extends StatelessWidget {
  const PalmEssenceSection({required this.cards, super.key});

  final List<PalmEssenceCard> cards;

  @override
  Widget build(BuildContext context) => PalmSection(
    title: 'Tinh Hoa Bàn Tay',
    child: Column(
      children: [
        for (final card in cards) ...[
          PalmItemCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _IconDisc(card.icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (card.badge.isNotEmpty)
                        Text(card.badge, style: palmLabelStyle()),
                      if (card.title.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(card.title, style: palmTitleStyle()),
                      ],
                      if (card.subtitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(card.subtitle, style: palmBodyStyle()),
                      ],
                      if (card.highlight.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          card.highlight,
                          style: palmBodyStyle().copyWith(
                            fontWeight: FontWeight.w700,
                            color: HeritageColors.ink,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (card != cards.last) const SizedBox(height: 10),
        ],
      ],
    ),
  );
}

class _IconDisc extends StatelessWidget {
  const _IconDisc(this.name);

  final String name;

  /// Tên biểu tượng của bản web → biểu tượng của app (mặc định: ngôi sao).
  static IconData _icon(String name) => switch (name) {
    'compass' => Icons.explore_outlined,
    'sparkles' => Icons.auto_awesome_outlined,
    'calendar' => Icons.calendar_month_outlined,
    'heart' => Icons.favorite_border_rounded,
    'briefcase' => Icons.work_outline_rounded,
    _ => Icons.star_border_rounded,
  };

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: HeritageColors.gold),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [HeritageColors.lacquerTop, HeritageColors.lacquerBottom],
      ),
    ),
    child: Icon(_icon(name), size: 18, color: HeritageColors.onCrimson),
  );
}
