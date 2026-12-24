import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../domain/daily_fortune.dart';
import '../../domain/daily_view.dart';

const _gold = Color(0xFFF6D98B);

/// Thẻ vận khí gỗ gụ: điểm, hạng, Tứ Hóa nổi bật, hướng/màu hợp và hai lối tắt.
class DailyFortuneHero extends ConsumerWidget {
  const DailyFortuneHero({required this.fortune, super.key});

  final DailyFortune fortune;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personal = fortune.personal!;
    final tag = [
      personal.overallRating,
      personal.destinyNayin,
    ].where((e) => e.trim().isNotEmpty).join(' · ').toUpperCase();
    final colorArgb = luckyColorArgb(personal.luckyColor);
    return HeritageDarkPanel(
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _ScoreSeal(score: personal.overallScore),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (tag.isNotEmpty)
                      Text(
                        tag,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HeritageText.sans(
                          size: 9.5,
                          weight: 700,
                          color: const Color(0xFFF0CF82),
                          letterSpacing: 1,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      fortuneHeadline(personal),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.serif(
                        size: 14,
                        color: const Color(0xFFFFF9EC),
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 5),
                    _LuckyLine(
                      direction: personal.luckyDirection,
                      color: personal.luckyColor,
                      colorValue: colorArgb == null ? _gold : Color(colorArgb),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: HeritageCapsButton(
                  label: 'Hỏi AI Ngày',
                  tone: HeritageTone.obsidian,
                  expand: true,
                  fontSize: 11.5,
                  horizontalPadding: 14,
                  leading: Icons.auto_awesome,
                  onPressed: () => context.push(
                    '${AppRoute.chat}?prompt=${Uri.encodeQueryComponent(_prompt(fortune))}',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: HeritageCapsButton(
                  label: 'Ghi Giấc Mơ',
                  tone: HeritageTone.crimson,
                  expand: true,
                  fontSize: 11.5,
                  horizontalPadding: 14,
                  leadingWidget: const HeritageIcon(
                    HeritageIcons.mic,
                    size: 13,
                    color: HeritageColors.onCrimson,
                  ),
                  onPressed: () => showComingSoon(context, 'Ghi giấc mơ'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _prompt(DailyFortune fortune) {
    final suggested = fortune.aiSuggestedPrompt?.trim();
    if (suggested != null && suggested.isNotEmpty) return suggested;
    final d = fortune.date;
    return 'Hãy luận giải vận hạn ngày ${d.day}/${d.month}/${d.year} theo lá số của tôi.';
  }
}

class _ScoreSeal extends StatelessWidget {
  const _ScoreSeal({required this.score});
  final int score;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Vận khí $score trên 100 điểm',
    excludeSemantics: true,
    child: Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4A1410), Color(0xFF260A07)],
        ),
        border: Border.all(color: const Color(0xFFD4AF37), width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: const Color(0x66F0D388)),
          ),
          // Thu nhỏ vừa ô khi chữ hệ thống lớn, tránh tràn ra ngoài viền.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'VẬN KHÍ',
                  style: HeritageText.sans(
                    size: 8,
                    weight: 700,
                    color: const Color(0xFFE9C878),
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  '$score',
                  style: HeritageText.serif(
                    size: 24,
                    color: const Color(0xFFFFF8E8),
                    height: 1.1,
                  ),
                ),
                Text(
                  '/ 100 điểm',
                  style: HeritageText.sans(
                    size: 9,
                    weight: 600,
                    color: const Color(0xFFD8B464),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _LuckyLine extends StatelessWidget {
  const _LuckyLine({
    required this.direction,
    required this.color,
    required this.colorValue,
  });

  final String direction;
  final String color;
  final Color colorValue;

  @override
  Widget build(BuildContext context) {
    final base = HeritageText.sans(
      size: 10.5,
      weight: 400,
      color: const Color(0xFFE9DAC3),
      height: 1.4,
    );
    final spans = <InlineSpan>[
      if (direction.trim().isNotEmpty) ...[
        const TextSpan(text: 'Hướng: '),
        TextSpan(
          text: direction,
          style: base.copyWith(fontWeight: FontWeight.w700, color: _gold),
        ),
      ],
      if (direction.trim().isNotEmpty && color.trim().isNotEmpty)
        const TextSpan(text: ' · '),
      if (color.trim().isNotEmpty) ...[
        const TextSpan(text: 'Màu: '),
        TextSpan(
          text: color,
          style: base.copyWith(fontWeight: FontWeight.w700, color: colorValue),
        ),
      ],
    ];
    if (spans.isEmpty) return const SizedBox.shrink();
    return Text.rich(TextSpan(style: base, children: spans));
  }
}
