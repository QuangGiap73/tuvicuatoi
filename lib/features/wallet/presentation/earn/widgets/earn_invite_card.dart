import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../providers/earn_providers.dart';
import '../earn_actions.dart';

/// Khối "Mời Bạn Hữu": mã mời (sao chép), mã QR và nút chia sẻ. Mã QR mã hóa
/// chính mã mời để bạn bè nhập khi đăng ký.
class EarnInviteCard extends ConsumerWidget {
  const EarnInviteCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final referral = ref.watch(earnReferralProvider);
    final reward = referral.rewardPerInvite;
    final bonus = reward > 0 ? ' +$reward Xu' : '';
    return RepaintBoundary(
      child: HeritageFrame(
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    'Mời Bạn Hữu Nhận$bonus',
                    style: HeritageText.serif(
                      size: 14,
                      weight: 700,
                      color: HeritageColors.crimson,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                HeritageCapsButton(
                  label: 'Đã mời: ${referral.totalInvited}',
                  decorative: true,
                  size: HeritageCapsSize.pill,
                  fontSize: 10,
                  horizontalPadding: 12,
                  tone: HeritageTone.gold,
                  onPressed: null,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              reward > 0
                  ? 'Cả hai cùng nhận +$reward Xu khi bạn bè lập lá số đầu tiên'
                  : 'Cả hai cùng nhận Xu khi bạn bè lập lá số đầu tiên',
              style: HeritageText.sans(
                size: 11,
                weight: 400,
                color: HeritageColors.inkMuted,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            if (!referral.hasCode)
              Text(
                'Mã mời của bạn đang được tạo. Hãy kéo xuống để tải lại.',
                style: HeritageText.sans(
                  size: 11,
                  weight: 400,
                  color: HeritageColors.inkMuted,
                ),
              )
            else
              _CodeBlock(code: referral.code, reward: reward),
          ],
        ),
      ),
    );
  }
}

class _CodeBlock extends ConsumerWidget {
  const _CodeBlock({required this.code, required this.reward});

  final String code;
  final int reward;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Semantics(
        label: 'Mã QR mã mời $code',
        image: true,
        excludeSemantics: true,
        child: HeritageFrame(
          style: HeritageFrameStyle.tile,
          shadow: false,
          padding: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: QrImageView(
              data: code,
              size: 70,
              padding: EdgeInsets.zero,
              backgroundColor: Colors.transparent,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: HeritageColors.crimson,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: HeritageColors.ink,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            HeritageFrame(
              style: HeritageFrameStyle.field,
              shadow: false,
              padding: const EdgeInsets.fromLTRB(16, 8, 10, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      code,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.sans(
                        size: 12,
                        weight: 700,
                        color: HeritageColors.crimson,
                        letterSpacing: .5,
                      ),
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => EarnActions.copyCode(context, code),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      child: Text(
                        'Sao chép',
                        style: HeritageText.sans(
                          size: 10.5,
                          weight: 700,
                          color: HeritageColors.bronze,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            HeritageCapsButton(
              label: 'Chia Sẻ Mã Mời',
              expand: true,
              size: HeritageCapsSize.pill,
              fontSize: 11,
              tone: HeritageTone.gold,
              leading: Icons.ios_share_rounded,
              onPressed: () => EarnActions.shareCode(
                context,
                ref,
                code: code,
                reward: reward,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
