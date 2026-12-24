import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../../core/widgets/heritage/heritage_seal.dart';
import '../../../../../core/widgets/heritage/heritage_snack.dart';
import '../../../domain/earn_models.dart';
import '../../providers/earn_providers.dart';

/// Thẻ "Xem Video Ngắn". Hạn mức lấy từ máy chủ; phát quảng cáo trả thưởng cần
/// SDK quảng cáo nên nút hiện "Sắp có" (không thể nhận Xu nếu chưa xem thật,
/// vì máy chủ kiểm tra thời gian xem tối thiểu).
class EarnVideoCard extends ConsumerWidget {
  const EarnVideoCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(
      rewardedAdConfigProvider.select((value) => value.asData?.value),
    );
    final canTap = config == null || config.canWatch;
    return RepaintBoundary(
      child: HeritageFrame(
        style: HeritageFrameStyle.cardCompact,
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(22, 20, 18, 20),
        child: Row(
          children: [
            const HeritageSeal(
              icon: HeritageIcons.coin,
              size: 42,
              iconSize: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Xem Video Ngắn',
                    style: HeritageText.serif(
                      size: 13.5,
                      weight: 700,
                      color: HeritageColors.crimson,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _summary(config),
                    style: HeritageText.sans(
                      size: 10.5,
                      weight: 400,
                      color: HeritageColors.inkMuted,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            HeritageCapsButton(
              label: 'Xem Ngay',
              size: HeritageCapsSize.pill,
              fontSize: 11,
              horizontalPadding: 14,
              onPressed: canTap
                  ? () => showComingSoon(context, 'Xem video nhận Xu')
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  static String _summary(RewardedAdConfig? config) {
    if (config == null) return 'Xem video ngắn để nhận thêm Xu mỗi ngày.';
    if (!config.isEnabled) return 'Hiện chưa có video để xem.';
    final reward = config.rewardCoins > 0
        ? '+${config.rewardCoins} Xu / lượt'
        : '';
    if (config.remainingToday <= 0) {
      return 'Hôm nay đã xem đủ ${config.dailyLimit} lượt.'
          '${reward.isEmpty ? '' : ' · $reward'}';
    }
    if (config.cooldownRemainingSeconds > 0) {
      return 'Chờ ${config.cooldownRemainingSeconds} giây để xem lượt tiếp.'
          '${reward.isEmpty ? '' : ' · $reward'}';
    }
    return 'Còn ${config.remainingToday}/${config.dailyLimit} lượt hôm nay'
        '${reward.isEmpty ? '' : ' · $reward'}';
  }
}
