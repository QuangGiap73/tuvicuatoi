import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/router/auth_route_policy.dart';
import '../../../core/assets/mystic_assets.dart';
import '../../../core/theme/mystic_colors.dart';
import '../../../core/widgets/mystic_notification_dialog.dart';
import '../../../core/widgets/mystic_scaffold.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../../auth/presentation/login_required_dialog.dart';
import 'providers/home_providers.dart';
import 'widgets/home_menu_sheet.dart';

/// Phương án bố cục Home thứ hai. Trang này chỉ thay đổi presentation và dùng
/// chung toàn bộ provider/repository với Home V1.
class HomePageV2 extends ConsumerWidget {
  const HomePageV2({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final media = MediaQuery.of(context);
    return MysticScaffold(
      extendBodyBehindAppBar: true,
      background: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: Image.asset(
              MysticAssets.homeV2Background,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              cacheWidth: (media.size.width * media.devicePixelRatio)
                  .round()
                  .clamp(1, 854),
              filterQuality: FilterQuality.medium,
            ),
          ),
          const ColoredBox(color: Color(0x18010712)),
        ],
      ),
      appBar: _HomeV2AppBar(
        coinBalance: ref.watch(homeCoinBalanceProvider),
        onMenuPressed: () => _openMenu(context, ref),
        onWalletPressed: () => _openWallet(context, ref),
        onAddCoinPressed: () => _openWallet(context, ref),
      ),
      body: RefreshIndicator(
        color: MysticColors.gold,
        backgroundColor: MysticColors.midnight,
        onRefresh: () => ref.read(homeControllerProvider.notifier).refresh(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
              sliver: SliverToBoxAdapter(
                child: _DestinyHero(
                  onPressed: () => _openProtected(
                    context,
                    ref,
                    destination: AppRoute.myCharts,
                    icon: Icons.history_rounded,
                    message: 'Đăng nhập để xem các lá số của bạn.',
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverToBoxAdapter(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: .9,
                  child: Transform.translate(
                    offset: const Offset(0, -12),
                    child: _ChartPromotionCard(
                      onPressed: () => context.push(AppRoute.horoscope),
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 1),
              sliver: SliverToBoxAdapter(
                child: _FeaturedSectionTitle(
                  onViewAll: () => _showComingSoon(context),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
              sliver: SliverGrid(
                delegate: SliverChildListDelegate.fixed([
                  _FeatureCard(
                    asset: MysticAssets.homeV2FeatureA,
                    icon: Icons.menu_book_rounded,
                    title: 'Lá số Tử Vi',
                    description: 'Lá số chi tiết\nLuận giải chuyên sâu',
                    onPressed: () => context.push(AppRoute.horoscope),
                  ),
                  _FeatureCard(
                    asset: MysticAssets.homeV2FeatureB,
                    icon: Icons.calendar_month_rounded,
                    title: 'Vận hạn hôm nay',
                    description:
                        'Can Chi & Giờ hoàng đạo\nSoi vận trình mỗi ngày',
                    onPressed: () => context.push(AppRoute.dailyFortune),
                  ),
                  _FeatureCard(
                    asset: MysticAssets.homeV2FeatureC,
                    icon: Icons.chat_bubble_rounded,
                    title: 'Hỏi đáp Tử Vi',
                    description: 'Trợ lý AI giải đáp\nthắc mắc vận mệnh',
                    onPressed: () => _openChat(context, ref),
                  ),
                  _FeatureCard(
                    asset: MysticAssets.homeV2FeatureD,
                    icon: Icons.auto_stories_rounded,
                    title: 'Bài viết & Kiến thức',
                    description: 'Kho tàng tri thức\nTử Vi',
                    onPressed: () => context.push(AppRoute.articles),
                  ),
                ]),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 0,
                  crossAxisSpacing: 0,
                  childAspectRatio: 1.44,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 26),
              sliver: SliverToBoxAdapter(
                child: _HomeV2DailyMessageCard(
                  message: ref.watch(homeDailyMessageProvider),
                  year: ref.watch(homeAuspiciousYearProvider),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context) =>
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tính năng sẽ được hoàn thiện sau.')),
      );

  Future<void> _openMenu(BuildContext context, WidgetRef ref) {
    final user = ref.read(authControllerProvider).asData?.value?.user;
    return showHomeMenuSheet(
      context,
      isAuthenticated: user != null,
      userName: user?.fullName ?? '',
      avatarUrl: user?.avatarUrl,
      coinBalance: user?.coinBalance ?? 0,
      onLogin: () => context.push(AuthRoutePolicy.loginLocation(AppRoute.home)),
      onProfile: () => _openProtected(
        context,
        ref,
        destination: AppRoute.profile,
        icon: Icons.person_outline_rounded,
        message: 'Đăng nhập để xem và quản lý hồ sơ của bạn.',
      ),
      onHoroscope: () => context.push(AppRoute.horoscope),
      onInterpretation: () => context.push(AppRoute.interpretation),
      onDailyFortune: () => context.push(AppRoute.dailyFortune),
      onArticles: () => context.push(AppRoute.articles),
      onWallet: () => _openWallet(context, ref),
      onSavedCharts: () => _openProtected(
        context,
        ref,
        destination: AppRoute.myCharts,
        icon: Icons.history_rounded,
        message: 'Đăng nhập để xem và quản lý các lá số đã lưu.',
      ),
      onSettings: () => _openProtected(
        context,
        ref,
        destination: AppRoute.accountSettings,
        icon: Icons.settings_outlined,
        message: 'Đăng nhập để quản lý cài đặt tài khoản.',
      ),
      onPremium: () => _openProtected(
        context,
        ref,
        destination: '${AppRoute.coinPackages}?tab=membership',
        icon: Icons.workspace_premium_outlined,
        message: 'Đăng nhập để xem các gói hội viên.',
      ),
      onSupport: () => context.push(AppRoute.customerSupport),
      onPolicy: () => context.push(AppRoute.customerSupport),
      onLogout: () => _confirmLogout(context, ref),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await MysticNotificationDialog.show<bool>(
      context,
      dialog: MysticNotificationDialog(
        header: 'TÀI KHOẢN',
        title: 'Đăng xuất tài khoản?',
        description: 'Bạn có thể đăng nhập lại để tiếp tục sử dụng dữ liệu.',
        leading: const Icon(
          Icons.logout_rounded,
          color: Color(0xFFA13A2C),
          size: 38,
        ),
        cancelLabel: 'HỦY',
        confirmLabel: 'ĐĂNG XUẤT',
        onCancel: () => Navigator.of(context, rootNavigator: true).pop(false),
        onConfirm: () => Navigator.of(context, rootNavigator: true).pop(true),
      ),
    );
    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  Future<void> _openProtected(
    BuildContext context,
    WidgetRef ref, {
    required String destination,
    required IconData icon,
    required String message,
  }) async {
    if (ref.read(authControllerProvider).asData?.value != null) {
      context.push(destination);
      return;
    }
    final shouldLogin = await showLoginRequiredDialog(
      context,
      icon: icon,
      message: message,
    );
    if (shouldLogin == true && context.mounted) {
      context.push(AuthRoutePolicy.loginLocation(destination));
    }
  }

  Future<void> _openChat(BuildContext context, WidgetRef ref) => _openProtected(
    context,
    ref,
    destination: AppRoute.chat,
    icon: Icons.chat_bubble_outline_rounded,
    message: 'Đăng nhập để hỏi Tử Vi AI và lưu lịch sử trò chuyện.',
  );

  Future<void> _openWallet(BuildContext context, WidgetRef ref) =>
      _openProtected(
        context,
        ref,
        destination: AppRoute.wallet,
        icon: Icons.account_balance_wallet_outlined,
        message: 'Đăng nhập để xem số dư Xu và quản lý giao dịch.',
      );
}

class _HomeV2AppBar extends StatelessWidget implements PreferredSizeWidget {
  const _HomeV2AppBar({
    required this.coinBalance,
    required this.onMenuPressed,
    required this.onWalletPressed,
    required this.onAddCoinPressed,
  });

  final int coinBalance;
  final VoidCallback onMenuPressed;
  final VoidCallback onWalletPressed;
  final VoidCallback onAddCoinPressed;

  @override
  Size get preferredSize => const Size.fromHeight(66);

  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: 66,
    centerTitle: false,
    elevation: 0,
    scrolledUnderElevation: 0,
    backgroundColor: const Color(0xB0030D18),
    surfaceTintColor: Colors.transparent,
    shape: const Border(
      bottom: BorderSide(color: Color(0x807C5928), width: .7),
    ),
    leadingWidth: 58,
    leading: Padding(
      padding: const EdgeInsets.only(left: 13, top: 9, bottom: 9),
      child: _GoldCircleButton(
        icon: Icons.menu_rounded,
        tooltip: 'Mở menu',
        onTap: onMenuPressed,
      ),
    ),
    titleSpacing: 8,
    title: const Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tử Vi',
          style: TextStyle(
            color: Color(0xFFFFE2A5),
            fontFamily: 'serif',
            fontSize: 23,
            height: 1,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'DESTINY  •  INSIGHTS',
          style: TextStyle(
            color: Color(0xFFD5A946),
            fontSize: 7.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.7,
          ),
        ),
      ],
    ),
    actions: [
      GestureDetector(
        onTap: onWalletPressed,
        child: Container(
          height: 38,
          margin: const EdgeInsets.only(right: 10),
          padding: const EdgeInsets.fromLTRB(5, 3, 3, 3),
          decoration: BoxDecoration(
            color: const Color(0xD706111D),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFC39132)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 14,
                backgroundColor: Color(0xFFD79B26),
                child: Icon(
                  Icons.monetization_on_rounded,
                  size: 19,
                  color: Color(0xFFFFE79B),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$coinBalance Xu',
                style: const TextStyle(
                  color: Color(0xFFFFE8B6),
                  fontFamily: 'serif',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              _GoldCircleButton(
                icon: Icons.add_rounded,
                tooltip: 'Nạp Xu',
                filled: true,
                onTap: onAddCoinPressed,
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _GoldCircleButton extends StatelessWidget {
  const _GoldCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: filled ? const Color(0xFFFFCE55) : const Color(0x80071422),
      shape: CircleBorder(
        side: BorderSide(
          color: filled ? const Color(0xFFFFE49B) : const Color(0xFFC69232),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox.square(
          dimension: filled ? 30 : 38,
          child: Icon(
            icon,
            size: filled ? 21 : 23,
            color: filled ? const Color(0xFF4A310A) : const Color(0xFFFFD46A),
          ),
        ),
      ),
    ),
  );
}

class _DestinyHero extends StatelessWidget {
  const _DestinyHero({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 208,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: .69,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '✧  KHÁM PHÁ VẬN MỆNH  ✧',
                style: TextStyle(
                  color: Color(0xFFE2B95F),
                  fontSize: 11,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'CUNG TỬ VI',
                  maxLines: 1,
                  style: TextStyle(
                    color: Color(0xFFFFEAC0),
                    fontFamily: 'serif',
                    fontSize: 36,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .4,
                    shadows: [Shadow(color: Colors.black, blurRadius: 5)],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Lập Lá Số Tử Vi Trọn Đời & Luận Giải Tử Vi AI Chuẩn Xác 2026',
                maxLines: 2,
                style: TextStyle(
                  color: Color(0xFFEBCF91),
                  fontSize: 12,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Giải mã lá số – hiểu rõ bản thân – nắm bắt thời vận, để sống thuận thiên và chủ động hơn mỗi ngày.',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Color(0xFFE8DFCF),
                  fontSize: 11,
                  height: 1.32,
                ),
              ),
              const Spacer(),
              Transform.translate(
                offset: const Offset(0, -13),
                child: _GoldActionButton(
                  label: 'XEM LÁ SỐ CỦA TÔI',
                  onTap: onPressed,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ChartPromotionCard extends StatelessWidget {
  const _ChartPromotionCard({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 2.4,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final dpr = MediaQuery.devicePixelRatioOf(context);
        final cacheWidth = (constraints.maxWidth * dpr).round().clamp(1, 1000);
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              MysticAssets.homeV2ChartCard,
              fit: BoxFit.fill,
              cacheWidth: cacheWidth,
              filterQuality: FilterQuality.medium,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                17,
                constraints.maxWidth * .43,
                13,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '•  LẬP LÁ SỐ TỬ VI',
                    style: TextStyle(
                      color: Color(0xFFE5B95B),
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Khám phá bản mệnh',
                      maxLines: 1,
                      style: TextStyle(
                        color: Color(0xFFFFE6AF),
                        fontFamily: 'serif',
                        fontSize: 18.5,
                        height: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Giải mã lá số – hiểu rõ bản thân\nNắm bắt thời vận.',
                    maxLines: 2,
                    style: TextStyle(
                      color: Color(0xFFE8DFD0),
                      fontSize: 9.5,
                      height: 1.2,
                    ),
                  ),
                  const Spacer(),
                  Transform.translate(
                    offset: const Offset(0, -8),
                    child: _GoldActionButton(
                      label: 'LẬP LÁ SỐ NGAY',
                      onTap: onPressed,
                      compact: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _GoldActionButton extends StatelessWidget {
  const _GoldActionButton({
    required this.label,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: compact ? 29 : 35,
        padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFE39A), Color(0xFFE9AD36)],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFF815612), width: 1.2),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: const Color(0xFF2E1D08),
                  fontFamily: 'serif',
                  fontSize: compact ? 10 : 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: compact ? 6 : 8),
              Icon(
                Icons.arrow_forward_rounded,
                size: compact ? 15 : 17,
                color: const Color(0xFF2E1D08),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _FeaturedSectionTitle extends StatelessWidget {
  const _FeaturedSectionTitle({required this.onViewAll});

  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(width: 18, height: 1, color: const Color(0xFFD0A34C)),
      const SizedBox(width: 7),
      const Expanded(
        child: Text(
          'Tính năng nổi bật',
          style: TextStyle(
            color: Color(0xFFFFE2A3),
            fontFamily: 'serif',
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      TextButton(
        onPressed: onViewAll,
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFFE0BD73),
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Xem tất cả', style: TextStyle(fontSize: 12)),
            Icon(Icons.chevron_right_rounded, size: 16),
          ],
        ),
      ),
    ],
  );
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.asset,
    required this.icon,
    required this.title,
    required this.description,
    required this.onPressed,
  });

  final String asset;
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final cacheWidth =
          (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context))
              .round()
              .clamp(1, 650);
      return Semantics(
        button: true,
        label: title,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Transform.scale(
                  scale: 1.025,
                  child: Image.asset(
                    asset,
                    fit: BoxFit.fill,
                    cacheWidth: cacheWidth,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    13,
                    constraints.maxWidth * .39,
                    10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Color(0xFF07192A),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          size: 18,
                          color: const Color(0xFFFFD66A),
                        ),
                      ),
                      const Spacer(),
                      Transform.translate(
                        offset: const Offset(0, -5),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 24,
                              child: Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: const Color(0xFF2E1D0B),
                                  fontFamily: 'serif',
                                  fontSize: 11,
                                  height: 1.05,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            SizedBox(
                              height: 21,
                              child: Text(
                                description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF49341D),
                                  fontSize: 8.8,
                                  height: 1.18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _HomeV2DailyMessageCard extends StatelessWidget {
  const _HomeV2DailyMessageCard({required this.message, required this.year});

  final String message;
  final int year;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(15, 13, 15, 14),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xF20A2235), Color(0xF205121F)],
      ),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFB98A35), width: 1.1),
    ),
    child: Stack(
      children: [
        const Positioned(
          right: -8,
          top: -13,
          child: Icon(
            Icons.dark_mode_rounded,
            size: 72,
            color: Color(0x147FC7D2),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 35,
                  height: 35,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF071725),
                    border: Border.all(color: const Color(0xFFD6A74B)),
                  ),
                  child: const Icon(
                    Icons.explore_rounded,
                    color: Color(0xFFFFD66F),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'THÔNG ĐIỆP HÔM NAY',
                        style: TextStyle(
                          color: Color(0xFFD5AA52),
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.35,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Lời nhắn dành riêng cho bạn',
                        style: TextStyle(
                          color: Color(0xFFFFE4A7),
                          fontFamily: 'serif',
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFFE6B84D),
                  size: 17,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(13, 11, 13, 10),
              decoration: BoxDecoration(
                color: const Color(0x80112431),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: const Color(0x667E6631)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '“',
                    style: TextStyle(
                      color: Color(0xFFE8BA55),
                      fontFamily: 'serif',
                      fontSize: 25,
                      height: .75,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                        color: Color(0xFFF1E7D3),
                        fontSize: 12,
                        height: 1.38,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                const Expanded(
                  child: Divider(color: Color(0x667E6631), height: 1),
                ),
                const SizedBox(width: 9),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 12,
                  color: Color(0xFFD9AD55),
                ),
                const SizedBox(width: 5),
                Text(
                  'Ngày cát lành  •  $year',
                  style: const TextStyle(
                    color: Color(0xFFCDBB95),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}
