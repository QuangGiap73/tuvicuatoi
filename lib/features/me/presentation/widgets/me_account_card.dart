import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../home/domain/home_greeting.dart';
import '../providers/me_providers.dart';
import '../me_actions.dart';
import 'me_avatar.dart';
import 'me_guest_card.dart';

const _gold = Color(0xFFF5DC93);

/// Thẻ gỗ gụ đầu tab: avatar, tên, hạng hội viên và ví Xu với 2 lối tắt.
/// Khách chưa đăng nhập thấy thẻ mời đăng nhập thay vào đó.
class MeAccountCard extends ConsumerWidget {
  const MeAccountCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(meProfileProvider.select((p) => p != null));
    if (!signedIn) return const MeGuestCard();
    return const HeritageDarkPanel(
      padding: EdgeInsets.fromLTRB(22, 24, 22, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [_ProfileRow(), SizedBox(height: 14), _WalletBox()],
      ),
    );
  }
}

class _ProfileRow extends ConsumerWidget {
  const _ProfileRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(meProfileProvider);
    if (profile == null) return const SizedBox.shrink();
    return Row(
      children: [
        const MeAvatar(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                profile.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HeritageText.serif(
                  size: 15,
                  color: const Color(0xFFFFF9EC),
                ),
              ),
              Text(
                profile.email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HeritageText.sans(
                  size: 10.5,
                  weight: 400,
                  color: const Color(0xC7F7F1E5),
                ),
              ),
              const SizedBox(height: 5),
              Align(
                alignment: Alignment.centerLeft,
                child: _MemberBadge(label: profile.badge),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        HeritageCapsButton(
          label: 'Đổi ảnh',
          tone: HeritageTone.obsidian,
          size: HeritageCapsSize.pill,
          fontSize: 10.5,
          horizontalPadding: 16,
          onPressed: () => MeActions.changeAvatar(context, ref),
        ),
      ],
    );
  }
}

class _MemberBadge extends StatelessWidget {
  const _MemberBadge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(99),
      gradient: const LinearGradient(
        colors: [Color(0xFFF2D58A), Color(0xFFC9A35B)],
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.workspace_premium_outlined,
            size: 11,
            color: Color(0xFF20110C),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HeritageText.sans(
                size: 9.5,
                weight: 700,
                color: const Color(0xFF20110C),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Ô con gỗ gụ: số dư + "Biên lai" + 2 nút Nạp Xu / Kiếm Xu.
class _WalletBox extends StatelessWidget {
  const _WalletBox();

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.cardDarkTile,
    shadow: false,
    fillWidth: true,
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      children: [_BalanceRow(), SizedBox(height: 12), _ActionRow()],
    ),
  );
}

class _BalanceRow extends ConsumerWidget {
  const _BalanceRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(meBalanceProvider);
    final unlimited = ref.watch(meUnlimitedCoinsProvider);
    final text = unlimited
        ? 'Không giới hạn'
        : balance == null
        ? '—'
        : '${formatCoins(balance)} Xu';
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'SỐ DƯ VÍ XU THỐNG NHẤT',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HeritageText.sans(
                  size: 9.5,
                  weight: 500,
                  color: const Color(0xD9E7C87E),
                  letterSpacing: .6,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  const HeritageIcon(
                    HeritageIcons.coin,
                    size: 18,
                    color: Color(0xFFD4AF37),
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        text,
                        maxLines: 1,
                        style: HeritageText.serif(size: 20, color: _gold)
                            .copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        HeritageCapsButton(
          label: 'Biên lai',
          tone: HeritageTone.obsidian,
          size: HeritageCapsSize.pill,
          fontSize: 10,
          horizontalPadding: 18,
          trailing: Icons.chevron_right_rounded,
          onPressed: () => MeActions.receipts(context),
        ),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        flex: 112,
        child: HeritageCapsButton(
          label: 'Nạp Xu / VIP',
          leading: Icons.workspace_premium_outlined,
          fontSize: 11,
          horizontalPadding: 12,
          expand: true,
          onPressed: () => MeActions.topUp(context),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        flex: 88,
        child: HeritageCapsButton(
          label: 'Kiếm Xu',
          tone: HeritageTone.gold,
          leading: Icons.auto_awesome_rounded,
          fontSize: 11,
          horizontalPadding: 12,
          expand: true,
          onPressed: () => MeActions.earnCoins(context),
        ),
      ),
    ],
  );
}
