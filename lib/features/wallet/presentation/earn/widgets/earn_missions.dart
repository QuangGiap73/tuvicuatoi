import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/wallet_models.dart';
import '../../providers/earn_providers.dart';
import '../../wallet_controller.dart';
import '../earn_actions.dart';

/// Nhiệm vụ do máy chủ cấp (lập lá số, cập nhật hồ sơ, đọc bài...). Danh sách
/// rỗng thì không chiếm chỗ.
class EarnMissions extends ConsumerWidget {
  const EarnMissions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final missions = ref.watch(earnMissionsProvider).items;
    if (missions.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        for (final mission in missions)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: EarnMissionTile(
              key: ValueKey(mission.code),
              mission: mission,
            ),
          ),
      ],
    );
  }
}

class EarnMissionTile extends ConsumerWidget {
  const EarnMissionTile({required this.mission, super.key});

  final CoinMission mission;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actionKey = mission.canVerify
        ? 'claim:${mission.code}'
        : 'start:${mission.code}';
    final busy = ref.watch(
      walletControllerProvider.select(
        (s) => s.activeActions.contains(actionKey),
      ),
    );
    final waiting = mission.isVerifying && !mission.canVerify;
    final disabled = mission.isCompleted || waiting || busy;
    final label = mission.isCompleted
        ? 'Đã xong'
        : mission.canVerify
        ? 'Nhận thưởng'
        : waiting
        ? 'Đang xác minh'
        : 'Tham gia';
    return RepaintBoundary(
      child: HeritageFrame(
        style: HeritageFrameStyle.cardCompact,
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(22, 18, 18, 18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    mission.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: HeritageText.serif(
                      size: 13,
                      weight: 700,
                      color: HeritageColors.crimson,
                      height: 1.25,
                    ),
                  ),
                  if (mission.description.trim().isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      mission.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.sans(
                        size: 10.5,
                        weight: 400,
                        color: HeritageColors.inkMuted,
                        height: 1.4,
                      ),
                    ),
                  ],
                  if (mission.rewardCoins > 0) ...[
                    const SizedBox(height: 3),
                    Text(
                      '+${mission.rewardCoins} Xu',
                      style: HeritageText.sans(
                        size: 11,
                        weight: 700,
                        color: HeritageColors.bronze,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            HeritageCapsButton(
              label: busy ? 'Đang xử lý…' : label,
              size: HeritageCapsSize.pill,
              fontSize: 11,
              horizontalPadding: 14,
              tone: mission.canVerify
                  ? HeritageTone.crimson
                  : HeritageTone.gold,
              onPressed: disabled
                  ? null
                  : () => EarnActions.mission(context, ref, mission),
            ),
          ],
        ),
      ),
    );
  }
}
