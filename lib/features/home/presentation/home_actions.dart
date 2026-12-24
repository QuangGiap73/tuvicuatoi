import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/router/auth_route_policy.dart';
import '../../../app/router/protected_navigation.dart';
import '../../../core/widgets/heritage/heritage_snack.dart';
import '../../../core/widgets/mystic_notification_dialog.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../domain/home_hero_content.dart';
import 'widgets/home_menu_sheet.dart';

/// Điều hướng và hành động của Trang chủ, tách khỏi widget để mỗi widget chỉ
/// lo hiển thị.
abstract final class HomeActions {
  static void comingSoon(BuildContext context, String feature) =>
      showComingSoon(context, feature);

  static void runHero(BuildContext context, WidgetRef ref, HomeHeroAction a) {
    switch (a) {
      case HomeHeroAction.dailyFortune:
        context.go(AppRoute.dailyFortune);
      case HomeHeroAction.askAi:
        openChat(context, ref);
      case HomeHeroAction.recordDream:
        comingSoon(context, 'Thu âm giấc mơ');
      case HomeHeroAction.castCoins:
        comingSoon(context, 'Gieo quẻ Kinh Dịch');
    }
  }

  static Future<void> openWallet(
    BuildContext context,
    WidgetRef ref,
  ) => _openProtected(
    context,
    ref,
    destination: AppRoute.wallet,
    icon: Icons.account_balance_wallet_outlined,
    message:
        'Đăng nhập để xem số dư Xu, điểm danh, làm nhiệm vụ và quản lý giao dịch của bạn.',
  );

  static Future<void> openChat(BuildContext context, WidgetRef ref) =>
      openAiChat(context, ref);

  static Future<void> login(BuildContext context) =>
      context.push(AuthRoutePolicy.loginLocation(AppRoute.home));

  /// Mở menu bên (giữ nguyên giao diện cũ) khi bấm avatar.
  static Future<void> openMenu(BuildContext context, WidgetRef ref) {
    final user = ref.read(authControllerProvider).asData?.value?.user;
    return showHomeMenuSheet(
      context,
      isAuthenticated: user != null,
      userName: user?.fullName ?? '',
      avatarUrl: user?.avatarUrl,
      coinBalance: user?.coinBalance ?? 0,
      onLogin: () => login(context),
      onProfile: () => _openProtected(
        context,
        ref,
        destination: AppRoute.wallet,
        icon: Icons.person_outline_rounded,
        message:
            'Đăng nhập để xem hồ sơ, quyền lợi thành viên và đồng bộ dữ liệu của bạn.',
      ),
      onHoroscope: () => context.go(AppRoute.horoscope),
      onInterpretation: () => context.push(AppRoute.interpretation),
      onDailyFortune: () => context.go(AppRoute.dailyFortune),
      onArticles: () => context.push(AppRoute.articles),
      onWallet: () => openWallet(context, ref),
      onSavedCharts: () => _openProtected(
        context,
        ref,
        destination: AppRoute.myCharts,
        icon: Icons.history_rounded,
        message: 'Đăng nhập để xem và quản lý các lá số bạn đã lưu.',
      ),
      onSettings: () => _openProtected(
        context,
        ref,
        destination: AppRoute.accountSettings,
        icon: Icons.settings_outlined,
        message: 'Đăng nhập để quản lý bảo mật và cài đặt tài khoản.',
      ),
      onPremium: () => _openProtected(
        context,
        ref,
        destination: '${AppRoute.coinPackages}?tab=membership',
        icon: Icons.workspace_premium_outlined,
        message: 'Đăng nhập để xem và nâng cấp quyền lợi thành viên Premium.',
      ),
      onSupport: () => context.push(AppRoute.customerSupport),
      onPolicy: () => context.push(AppRoute.customerSupport),
      onLogout: () => _confirmLogout(context, ref),
    );
  }

  static Future<void> _confirmLogout(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await MysticNotificationDialog.show<bool>(
      context,
      dialog: MysticNotificationDialog(
        header: 'TÀI KHOẢN',
        title: 'Đăng xuất tài khoản?',
        description:
            'Bạn vẫn có thể đăng nhập lại để tiếp tục sử dụng dữ liệu đã đồng bộ.',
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

  static Future<void> _openProtected(
    BuildContext context,
    WidgetRef ref, {
    required String destination,
    required IconData icon,
    required String message,
  }) => openProtectedRoute(
    context,
    ref,
    destination: destination,
    icon: icon,
    message: message,
  );
}
