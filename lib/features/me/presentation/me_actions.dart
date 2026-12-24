import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/router/auth_route_policy.dart';
import '../../../core/widgets/heritage/heritage_snack.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../../profile/presentation/avatar_actions.dart';
import '../domain/me_menu.dart';

/// Toàn bộ thao tác điều hướng của tab "Ví & Tôi" ở một chỗ, để widget chỉ lo
/// hiển thị.
abstract final class MeActions {
  static void open(
    BuildContext context,
    WidgetRef ref,
    MeDestination destination,
  ) {
    switch (destination) {
      case MeDestination.personalProfile:
        context.push(AppRoute.personalProfile);
      case MeDestination.avatarFrame:
        context.push(AppRoute.avatarFrame);
      case MeDestination.transactions:
        context.push(AppRoute.coinTransactions);
      case MeDestination.paymentOrders:
        context.push(AppRoute.paymentOrders);
      case MeDestination.vouchers:
        showComingSoon(context, 'Túi Gấm Ưu Đãi');
      case MeDestination.security:
        context.push(AppRoute.accountSettings);
      case MeDestination.appSettings:
        context.push(AppRoute.appSettings);
      case MeDestination.notifications:
        showComingSoon(context, 'Trung tâm thông báo');
      case MeDestination.library:
        context.push(AppRoute.articles);
      case MeDestination.homeWidget:
        showComingSoon(context, 'Tiện ích màn hình chính');
      case MeDestination.support:
      case MeDestination.legal:
        // Trang hỗ trợ đã gộp hotline, Zalo, email và các chính sách.
        context.push(AppRoute.customerSupport);
    }
  }

  static void topUp(BuildContext context) =>
      context.push(AppRoute.coinPackages);

  static void earnCoins(BuildContext context) =>
      context.push(AppRoute.earnCoins);

  static void receipts(BuildContext context) =>
      context.push(AppRoute.coinTransactions);

  static void login(BuildContext context) =>
      context.push(AuthRoutePolicy.loginLocation(AppRoute.wallet));

  static void register(BuildContext context) => context.push(AppRoute.register);

  static Future<void> logout(WidgetRef ref) =>
      ref.read(authControllerProvider.notifier).logout();

  /// Chọn ảnh → cắt → tải lên; báo kết quả bằng thông báo ngắn.
  static Future<void> changeAvatar(BuildContext context, WidgetRef ref) =>
      changeAvatarPhoto(context, ref);
}
