import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../domain/daily_view.dart';
import '../controllers/daily_fortune_controller.dart';
import '../controllers/daily_ui_providers.dart';

/// Tiêu đề màn + dòng ngày dương/âm + nút "Hôm nay".
class DailyHeader extends ConsumerWidget {
  const DailyHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(dailySelectedDateProvider);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Lịch & Vận Hôm Nay',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HeritageText.serif(size: 18, height: 1.2),
              ),
              const SizedBox(height: 3),
              Text(
                dailySubtitle(date),
                maxLines: 2,
                style: HeritageText.sans(
                  size: 11,
                  weight: 400,
                  color: HeritageColors.inkMuted,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        HeritageCapsButton(
          label: 'Hôm nay',
          tone: HeritageTone.gold,
          size: HeritageCapsSize.pill,
          fontSize: 10.5,
          horizontalPadding: 16,
          onPressed: () =>
              ref.read(dailyFortuneControllerProvider.notifier).today(),
        ),
      ],
    );
  }
}
