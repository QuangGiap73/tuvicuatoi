import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../domain/home_hero_content.dart';
import '../../domain/home_rhythm.dart';
import '../controllers/home_clock.dart';
import '../controllers/home_providers.dart';
import '../home_actions.dart';

/// Thẻ Hero gỗ gụ: nội dung đổi theo nhịp sáng/trưa/tối; ba nút tròn cho phép
/// xem trước nhịp khác mà không đổi giờ thật.
class HomeHeroCard extends ConsumerWidget {
  const HomeHeroCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rhythm = ref.watch(homeRhythmProvider);
    final content = HomeHeroContent.of(rhythm);
    return HeritageDarkPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _TagRow(rhythm: rhythm),
          const SizedBox(height: 14),
          Text(
            content.title,
            style: HeritageText.serif(
              size: 16,
              color: HeritageColors.silkIvory,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          const _Subtitle(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _HeroButton(
                  action: content.primary,
                  tone: HeritageTone.crimson,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroButton(
                  action: content.secondary,
                  tone: HeritageTone.gold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Subtitle extends ConsumerWidget {
  const _Subtitle();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Text(
    ref.watch(homeHeroSubtitleProvider),
    style: HeritageText.sans(
      size: 11,
      weight: 400,
      color: const Color(0xE0F7F1E5),
      height: 1.5,
    ),
  );
}

class _TagRow extends ConsumerWidget {
  const _TagRow({required this.rhythm});
  final HomeRhythm rhythm;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    children: [
      Expanded(
        child: Align(
          alignment: Alignment.centerLeft,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: HeritageCapsButton(
              label: rhythm.heading,
              onPressed: null,
              decorative: true,
              tone: HeritageTone.obsidian,
              size: HeritageCapsSize.pill,
              fontSize: 9.5,
              letterSpacing: .76,
              horizontalPadding: 14,
            ),
          ),
        ),
      ),
      const SizedBox(width: 8),
      for (final item in HomeRhythm.values) ...[
        _RhythmDot(
          rhythm: item,
          selected: item == rhythm,
          onTap: () => ref.read(homeRhythmProvider.notifier).select(item),
        ),
        if (item != HomeRhythm.values.last) const SizedBox(width: 6),
      ],
    ],
  );
}

class _RhythmDot extends StatelessWidget {
  const _RhythmDot({
    required this.rhythm,
    required this.selected,
    required this.onTap,
  });

  final HomeRhythm rhythm;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = switch (rhythm) {
      HomeRhythm.morning => HeritageIcons.sunrise,
      HomeRhythm.noon => HeritageIcons.sun,
      HomeRhythm.night => HeritageIcons.moon,
    };
    final name = switch (rhythm) {
      HomeRhythm.morning => 'sáng',
      HomeRhythm.noon => 'trưa',
      HomeRhythm.night => 'tối',
    };
    return Semantics(
      button: true,
      selected: selected,
      label: 'Xem nhịp $name',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: selected
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFF2D58A), Color(0xFFC9A35B)],
                    )
                  : null,
              color: selected ? null : const Color(0x1AFFFDF8),
              border: selected
                  ? null
                  : Border.all(color: const Color(0x57E7C87E)),
            ),
            child: Center(
              child: HeritageIcon(
                icon,
                size: 13,
                color: selected
                    ? const Color(0xFF3B1A10)
                    : const Color(0xFFF7F1E5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroButton extends ConsumerWidget {
  const _HeroButton({required this.action, required this.tone});

  final HomeHeroAction action;
  final HeritageTone tone;

  @override
  Widget build(BuildContext context, WidgetRef ref) => HeritageCapsButton(
    label: action.label,
    tone: tone,
    expand: true,
    fontSize: 11.5,
    horizontalPadding: 14,
    leadingWidget: action == HomeHeroAction.recordDream
        ? HeritageIcon(HeritageIcons.mic, size: 13, color: tone.foreground)
        : null,
    onPressed: () => HomeActions.runHero(context, ref, action),
  );
}
