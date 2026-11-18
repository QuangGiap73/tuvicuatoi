import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/pages/auth_gate_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../features/ai_chat/presentation/ai_chat_page.dart';
import '../../features/articles/presentation/article_detail_page.dart';
import '../../features/articles/presentation/articles_page.dart';
import '../../features/daily_fortune/presentation/daily_fortune_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/home/presentation/home_page_v2.dart';
import '../../features/horoscope/presentation/horoscope_page.dart';
import '../../features/horoscope/presentation/chart_result_page.dart';
import '../../features/horoscope/presentation/my_charts_page.dart';
import '../../features/interpretation/presentation/interpretation_page.dart';
import '../../features/palace_detail/presentation/palace_detail_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/profile/presentation/personal_profile_page.dart';
import '../../features/profile/presentation/edit_profile_page.dart';
import '../../features/profile/presentation/account_settings_page.dart';
import '../../features/support/presentation/customer_support_page.dart';
import '../../features/wallet/presentation/wallet_page.dart';
import '../../features/wallet/presentation/coin_packages_page.dart';
import '../../features/wallet/presentation/state/top_up_state.dart';
import '../../features/wallet/presentation/coin_transactions_page.dart';
import '../../features/wallet/presentation/payment_orders_page.dart';
import '../../features/wallet/presentation/payment_order_detail_page.dart';
import 'app_shell.dart';
import 'auth_route_policy.dart';
import 'branch_navigation_history.dart';

abstract final class AppRoute {
  static const home = '/';
  static const homeV2 = '/home-v2';
  static const horoscope = '/horoscope';
  static const chartResult = '/horoscope/result';
  static const interpretation = '/horoscope/interpretation';
  static const palaceDetail = '/horoscope/palace-detail';
  static const myCharts = '/profile/charts';
  static const chat = '/ai-chat';
  static const dailyFortune = '/daily-fortune';
  static const articles = '/articles';
  static const wallet = '/wallet';
  static const coinPackages = '/wallet/packages';
  static const coinTransactions = '/wallet/transactions';
  static const paymentOrders = '/wallet/orders';
  static const profile = '/profile';
  static const personalProfile = '/profile/personal';
  static const editProfile = '/profile/personal/edit';
  static const accountSettings = '/profile/settings';
  static const customerSupport = '/support';
  static const authGate = '/auth-gate';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const welcome = '/welcome';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoute.authGate,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final location = state.matchedLocation;
      final isAuthRoute =
          location == AppRoute.welcome ||
          location == AppRoute.login ||
          location == AppRoute.register ||
          location == AppRoute.forgotPassword;
      final isGate = location == AppRoute.authGate;
      final isPasswordRecovery = location == AppRoute.forgotPassword;

      if (auth.isLoading) {
        return isAuthRoute || isGate ? null : AppRoute.authGate;
      }
      final isAuthenticated = auth.asData?.value != null;
      if (isAuthenticated) {
        if (isPasswordRecovery) return null;
        if (!isAuthRoute && !isGate) return null;
        return AuthRoutePolicy.safeRedirect(
              state.uri.queryParameters['redirect'],
            ) ??
            AppRoute.home;
      }
      // Mở app khi chưa đăng nhập tại màn tổng quan xác thực. Người dùng vẫn
      // có thể chọn "Khám phá không cần đăng nhập" để vào khu vực công khai.
      if (isGate) return AppRoute.welcome;
      if (isAuthRoute) return null;
      if (AuthRoutePolicy.requiresAuthentication(location)) {
        return AuthRoutePolicy.loginLocation(state.uri.toString());
      }
      return null;
    },
    routes: [
      GoRoute(path: AppRoute.authGate, builder: (_, _) => const AuthGatePage()),
      GoRoute(path: AppRoute.welcome, builder: (_, _) => const WelcomePage()),
      GoRoute(path: AppRoute.login, builder: (_, _) => const LoginPage()),
      GoRoute(path: AppRoute.register, builder: (_, _) => const RegisterPage()),
      GoRoute(
        path: AppRoute.forgotPassword,
        builder: (_, state) => ForgotPasswordPage(
          initialEmail: state.uri.queryParameters['email'] ?? '',
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            navigatorKey: appBranchNavigatorKeys[0],
            routes: [
              GoRoute(
                path: AppRoute.home,
                builder: (_, _) => const HomePage(),
                routes: [
                  GoRoute(
                    path: 'home-v2',
                    builder: (_, _) => const HomePageV2(),
                  ),
                  GoRoute(
                    path: 'daily-fortune',
                    builder: (_, _) => const DailyFortunePage(),
                  ),
                  GoRoute(
                    path: 'articles',
                    builder: (_, state) => ArticlesPage(
                      missionCode: state.uri.queryParameters['missionCode'],
                    ),
                    routes: [
                      GoRoute(
                        path: ':slug',
                        builder: (_, state) => ArticleDetailPage(
                          slug: state.pathParameters['slug'] ?? '',
                          missionCode: state.uri.queryParameters['missionCode'],
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'support',
                    builder: (_, _) => const CustomerSupportPage(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: appBranchNavigatorKeys[1],
            routes: [
              GoRoute(
                path: AppRoute.horoscope,
                builder: (_, _) => const HoroscopePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: appBranchNavigatorKeys[2],
            routes: [
              GoRoute(
                path: AppRoute.chat,
                builder: (_, state) => AiChatPage(
                  initialPrompt: state.uri.queryParameters['prompt'],
                  openHistory: state.uri.queryParameters['history'] == 'true',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: appBranchNavigatorKeys[3],
            routes: [
              GoRoute(
                path: AppRoute.wallet,
                builder: (_, _) => const WalletPage(),
                routes: [
                  GoRoute(
                    path: 'packages',
                    builder: (_, state) => CoinPackagesPage(
                      initialTab:
                          state.uri.queryParameters['tab'] == 'membership'
                          ? TopUpTab.membership
                          : TopUpTab.coins,
                    ),
                  ),
                  GoRoute(
                    path: 'transactions',
                    builder: (_, _) => const CoinTransactionsPage(),
                  ),
                  GoRoute(
                    path: 'orders',
                    builder: (_, _) => const PaymentOrdersPage(),
                    routes: [
                      GoRoute(
                        path: ':orderId',
                        builder: (_, state) => PaymentOrderDetailPage(
                          orderId: state.pathParameters['orderId'] ?? '',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: appBranchNavigatorKeys[4],
            routes: [
              GoRoute(
                path: AppRoute.profile,
                builder: (_, _) => const ProfilePage(),
                routes: [
                  GoRoute(
                    path: 'personal',
                    builder: (_, _) => const PersonalProfilePage(),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (_, _) => const EditProfilePage(),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'charts',
                    builder: (_, _) => const MyChartsPage(),
                  ),
                  GoRoute(
                    path: 'settings',
                    builder: (_, _) => const AccountSettingsPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoute.chartResult,
        builder: (_, state) =>
            ChartResultPage(openInterpretationOnArrival: state.extra == true),
      ),
      GoRoute(
        path: AppRoute.interpretation,
        builder: (_, _) => const InterpretationPage(),
      ),
      GoRoute(
        path: AppRoute.palaceDetail,
        builder: (_, _) => const PalaceDetailPage(),
      ),
    ],
  );
  ref.listen(authControllerProvider, (_, _) => router.refresh());
  ref.onDispose(router.dispose);
  return router;
});
