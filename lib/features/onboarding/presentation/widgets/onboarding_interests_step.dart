import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_background.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_controls.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import 'onboarding_options.dart';
import 'onboarding_step_header.dart';

class OnboardingInterestsStep extends StatelessWidget {
  const OnboardingInterestsStep({
    required this.language,
    required this.pillars,
    required this.onLanguage,
    required this.onTogglePillar,
    super.key,
  });

  final OnboardingLanguage language;
  final Set<OnboardingPillar> pillars;
  final ValueChanged<OnboardingLanguage> onLanguage;
  final ValueChanged<OnboardingPillar> onTogglePillar;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const OnboardingStepHeader(
        eyebrow: 'BƯỚC 1 · KHAI MỞ DI SẢN',
        title: 'Điều bạn quan tâm nhất hôm nay?',
        subtitle:
            'Chọn ngôn ngữ & các trụ cột yêu thích để cá nhân hóa '
            'Trang Chủ.',
      ),
      const SizedBox(height: 18),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final item in OnboardingLanguage.values)
            HeritageCapsButton(
              label: item.label,
              size: HeritageCapsSize.pill,
              tone: item == language ? HeritageTone.crimson : HeritageTone.gold,
              onPressed: () => onLanguage(item),
            ),
        ],
      ),
      const SizedBox(height: 18),
      const HeritageSectionTitle('CHỌN TRỤ CỘT ĐỒNG HÀNH'),
      const SizedBox(height: 14),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Column(
          children: [
            for (final pillar in OnboardingPillar.values) ...[
              _PillarCard(
                pillar: pillar,
                selected: pillars.contains(pillar),
                onTap: () => onTogglePillar(pillar),
              ),
              if (pillar != OnboardingPillar.values.last)
                const SizedBox(height: 8),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
    ],
  );
}

class _PillarCard extends StatelessWidget {
  const _PillarCard({
    required this.pillar,
    required this.selected,
    required this.onTap,
  });

  final OnboardingPillar pillar;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: '${pillar.title}. ${pillar.subtitle}',
    excludeSemantics: true,
    child: HeritageFrame(
      style: HeritageFrameStyle.cardCompact,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(19, 12, 19, 12),
      child: Row(
        children: [
          HeritageIconBadge(icon: pillar.icon),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  pillar.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HeritageText.serif(size: 13),
                ),
                const SizedBox(height: 3),
                Text(
                  pillar.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: HeritageText.sans(
                    size: 10.5,
                    color: HeritageColors.inkMuted,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          HeritageCheckMark(checked: selected),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------- Bước 2 ---
