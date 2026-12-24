import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/router/auth_route_policy.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_background.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../home/domain/home_greeting.dart';
import '../providers/earn_providers.dart';
import '../wallet_controller.dart';
import 'widgets/earn_check_in_card.dart';
import 'widgets/earn_invite_card.dart';
import 'widgets/earn_missions.dart';
import 'widgets/earn_video_card.dart';

/// SH-02 Kiếm Xu Miễn Phí: điểm danh 7 ngày, video, nhiệm vụ và mời bạn. Trang
/// chỉ ghép các khối; mỗi khối tự theo dõi đúng phần dữ liệu của nó.
class EarnCoinsPage extends ConsumerWidget {
  const EarnCoinsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => HeritageScaffold(
    title: 'Kiếm Xu Miễn Phí',
    trailingReserve: 108,
    onBack: () =>
        context.canPop() ? context.pop() : context.go(AppRoute.wallet),
    trailing: const _BalancePill(),
    body: RefreshIndicator(
      color: HeritageColors.crimson,
      onRefresh: () async {
        ref.invalidate(rewardedAdConfigProvider);
        await ref
            .read(walletControllerProvider.notifier)
            .refresh(quietly: true);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              14,
              14,
              14,
              MediaQuery.paddingOf(context).bottom + 28,
            ),
            sliver: const SliverToBoxAdapter(child: _Content()),
          ),
        ],
      ),
    ),
  );
}

class _BalancePill extends ConsumerWidget {
  const _BalancePill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(earnBalanceProvider);
    if (balance == null) return const SizedBox.shrink();
    return HeritageCapsButton(
      label: '${formatCoins(balance)} Xu',
      decorative: true,
      tone: HeritageTone.gold,
      size: HeritageCapsSize.pill,
      fontSize: 11,
      horizontalPadding: 12,
      leadingWidget: const HeritageIcon(
        HeritageIcons.coin,
        color: HeritageColors.onGold,
        size: 14,
      ),
      onPressed: null,
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(earnStatusProvider);
    return switch (status.stage) {
      EarnStage.guest => const _GuestCard(),
      EarnStage.loading => const Padding(
        padding: EdgeInsets.symmetric(vertical: 80),
        child: Center(
          child: CircularProgressIndicator(color: HeritageColors.crimson),
        ),
      ),
      EarnStage.failed => _ErrorCard(message: status.error),
      EarnStage.ready => const _Sections(),
    };
  }
}

class _Sections extends StatelessWidget {
  const _Sections();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Center(child: _Ribbon()),
      SizedBox(height: 14),
      EarnCheckInCard(),
      SizedBox(height: 22),
      Center(child: HeritageSectionTitle('NHIỆM VỤ HẰNG NGÀY')),
      SizedBox(height: 14),
      EarnVideoCard(),
      EarnMissions(),
      SizedBox(height: 14),
      EarnInviteCard(),
    ],
  );
}

class _Ribbon extends StatelessWidget {
  const _Ribbon();

  @override
  Widget build(BuildContext context) => const HeritageCapsButton(
    label: 'Điểm Danh Tích Lộc 7 Ngày',
    decorative: true,
    tone: HeritageTone.obsidian,
    size: HeritageCapsSize.pill,
    fontSize: 11,
    horizontalPadding: 22,
    onPressed: null,
  );
}

class _GuestCard extends StatelessWidget {
  const _GuestCard();

  @override
  Widget build(BuildContext context) => _Notice(
    title: 'Đăng nhập để kiếm Xu',
    message:
        'Điểm danh 7 ngày, làm nhiệm vụ và mời bạn bè để nhận Xu miễn phí.',
    action: 'Đăng nhập',
    onAction: () =>
        context.push(AuthRoutePolicy.loginLocation(AppRoute.earnCoins)),
  );
}

class _ErrorCard extends ConsumerWidget {
  const _ErrorCard({this.message});

  final String? message;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Notice(
    title: 'Chưa tải được dữ liệu',
    message: message ?? 'Vui lòng thử lại.',
    action: 'Thử lại',
    onAction: () => ref.read(walletControllerProvider.notifier).refresh(),
  );
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.title,
    required this.message,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String message;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    fillWidth: true,
    shadow: false,
    padding: const EdgeInsets.fromLTRB(26, 26, 26, 26),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: HeritageText.serif(
            size: 14,
            weight: 700,
            color: HeritageColors.crimson,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 11.5,
            weight: 400,
            color: HeritageColors.inkMuted,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 14),
        HeritageCapsButton(label: action, onPressed: onAction),
      ],
    ),
  );
}
