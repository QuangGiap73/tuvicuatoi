import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/ai_chat/presentation/ai_chat_page.dart';
import '../../features/articles/presentation/article_detail_page.dart';
import '../../features/articles/presentation/articles_page.dart';
import '../../features/daily_fortune/presentation/daily_fortune_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/horoscope/presentation/horoscope_page.dart';
import '../../features/horoscope/presentation/somenh_page.dart';
import '../../features/horoscope/presentation/chart_result_page.dart';
import '../../features/horoscope/presentation/my_charts_page.dart';
import '../../features/interpretation/presentation/interpretation_page.dart';
import '../../features/interpretation/presentation/reading_page.dart';
import '../../features/onboarding/presentation/controllers/onboarding_seen_controller.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/me/presentation/me_page.dart';
import '../../features/splash/presentation/splash_page.dart';
import '../../features/profile/presentation/avatar_frame_page.dart';
import '../../features/profile/presentation/birth_profile_page.dart';
import '../../features/profile/presentation/account_settings_page.dart';
import '../../features/settings/presentation/app_settings_page.dart';
import '../../features/support/presentation/support_page.dart';
import '../../features/wallet/presentation/earn/earn_coins_page.dart';
import '../../features/wallet/presentation/packages/coin_packages_page.dart';
import '../../features/wallet/presentation/state/top_up_state.dart';
import '../../features/wallet/presentation/transactions/coin_transactions_page.dart';
import '../../features/wallet/presentation/orders/payment_orders_page.dart';
import '../../features/wallet/presentation/orders/payment_order_detail_page.dart';
import 'app_shell.dart';
import 'auth_route_policy.dart';
import 'branch_navigation_history.dart';
import '../../features/kinh_dich/presentation/pages/kd_hexagram_page.dart';
import '../../features/kinh_dich/presentation/pages/kd_hub_page.dart';
import '../../features/kinh_dich/presentation/pages/kd_result_page.dart';
import '../../features/kinh_dich/state/kd_hub_state.dart';
import '../../features/phong_thuy/presentation/pages/pt_hub_page.dart';
import '../../features/phong_thuy/state/pt_hub_state.dart';
import '../../features/palm/presentation/pages/palm_audio_page.dart';
import '../../features/palm/presentation/pages/palm_camera_page.dart';
import '../../features/palm/presentation/pages/palm_mole_page.dart';
import '../../features/palm/presentation/pages/palm_mole_result_page.dart';
import '../../features/palm/presentation/pages/palm_history_page.dart';
import '../../features/palm/presentation/pages/palm_result_page.dart';
import '../../features/palm/presentation/pages/palm_review_page.dart';
import '../../features/palm/presentation/pages/palm_scan_page.dart';
import '../../features/palm/presentation/pages/palm_start_page.dart';

abstract final class AppRoute {
  static const home = '/';
  static const horoscope = '/horoscope';
  static const createChart = '/horoscope/new';
  static const chartResult = '/horoscope/result';
  static const interpretation = '/horoscope/interpretation';
  static const reading = '/horoscope/interpretation/read';
  static const myCharts = '/profile/charts';
  static const chat = '/ai-chat';
  static const dailyFortune = '/daily-fortune';
  static const articles = '/articles';
  static const wallet = '/wallet';
  static const earnCoins = '/wallet/earn';
  static const coinPackages = '/wallet/packages';
  static const coinTransactions = '/wallet/transactions';
  static const paymentOrders = '/wallet/orders';
  static const profile = '/profile';
  static const personalProfile = '/profile/personal';
  static const avatarFrame = '/profile/avatar';
  static const accountSettings = '/profile/settings';
  static const appSettings = '/profile/app-settings';
  static const customerSupport = '/support';
  static const phongThuy = '/phong-thuy';
  static const kinhDich = '/kinh-dich';
  static const kinhDichResult = '/kinh-dich/result';
  static String kinhDichHexagram(int id) => '/kinh-dich/hexagram/$id';
  static const palm = '/palm';
  static const palmCamera = '/palm/camera';
  static const palmReview = '/palm/review';
  static const palmScan = '/palm/scan';
  static const palmHistory = '/palm/history';
  static const palmResult = '/palm/result';
  static String palmResultOf(String scanId) => '$palmResult/$scanId';
  static const palmMoles = '/palm/moles';
  static String palmMolesOf(String scanId) => '$palmMoles/$scanId';
  static String palmMoleResultOf(String scanId) => '$palmMoles/$scanId/result';
  static const palmAudio = '/palm/audio';
  static String palmAudioOf(String scanId) => '$palmAudio/$scanId';
  static const authGate = '/auth-gate';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const onboarding = '/onboarding';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoute.authGate,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final onboardingSeen = ref.read(onboardingSeenProvider);
      final forceOnboarding = ref.read(alwaysShowOnboardingProvider);
      final location = state.matchedLocation;
      final isAuthRoute =
          location == AppRoute.login ||
          location == AppRoute.register ||
          location == AppRoute.forgotPassword;
      final isGate = location == AppRoute.authGate;
      final isOnboarding = location == AppRoute.onboarding;
      final isPasswordRecovery = location == AppRoute.forgotPassword;

      if (auth.isLoading || onboardingSeen.isLoading) {
        return isAuthRoute || isGate || isOnboarding ? null : AppRoute.authGate;
      }
      final isAuthenticated = auth.asData?.value != null;
      if (isAuthenticated) {
        // Chế độ kiểm tra: hiện onboarding cả với người đã đăng nhập, một lần
        // mỗi lần mở app (hoàn tất onboarding ghi cờ đã xem trong phiên).
        if (forceOnboarding && onboardingSeen.asData?.value == false) {
          return isOnboarding ? null : AppRoute.onboarding;
        }
        if (isPasswordRecovery) return null;
        if (!isAuthRoute && !isGate && !isOnboarding) return null;
        return AuthRoutePolicy.safeRedirect(
              state.uri.queryParameters['redirect'],
            ) ??
            AppRoute.home;
      }
      // Mở app khi chưa đăng nhập tại màn tổng quan xác thực. Người dùng vẫn
      // có thể chọn "Khám phá không cần đăng nhập" để vào khu vực công khai.
      // Lần đầu mở app thì xem onboarding trước, các lần sau vào màn chào.
      if (isGate) {
        return onboardingSeen.asData?.value == false
            ? AppRoute.onboarding
            : AppRoute.login;
      }
      if (isAuthRoute || isOnboarding) return null;
      if (AuthRoutePolicy.requiresAuthentication(location)) {
        return AuthRoutePolicy.loginLocation(state.uri.toString());
      }
      return null;
    },
    routes: [
      GoRoute(path: AppRoute.authGate, builder: (_, _) => const SplashPage()),
      GoRoute(
        path: AppRoute.onboarding,
        builder: (_, _) => const OnboardingPage(),
      ),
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
                    builder: (_, _) => const SupportPage(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: appBranchNavigatorKeys[1],
            routes: [
              GoRoute(
                path: AppRoute.dailyFortune,
                builder: (_, _) => const DailyFortunePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: appBranchNavigatorKeys[2],
            routes: [
              GoRoute(
                path: AppRoute.horoscope,
                builder: (_, _) => const SoMenhPage(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (_, _) => const HoroscopePage(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: appBranchNavigatorKeys[3],
            routes: [
              GoRoute(
                path: AppRoute.wallet,
                builder: (_, _) => const MePage(),
                routes: [
                  GoRoute(
                    path: 'earn',
                    builder: (_, _) => const EarnCoinsPage(),
                  ),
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
              GoRoute(
                path: AppRoute.profile,
                // Hồ sơ gốc đã gộp vào tab Ví & Tôi; chỉ các màn con còn dùng.
                redirect: (_, state) =>
                    state.uri.path == AppRoute.profile ? AppRoute.wallet : null,
                routes: [
                  GoRoute(
                    path: 'personal',
                    builder: (_, _) => const BirthProfilePage(),
                  ),
                  GoRoute(
                    path: 'avatar',
                    builder: (_, _) => const AvatarFramePage(),
                  ),
                  GoRoute(
                    path: 'charts',
                    builder: (_, _) => const MyChartsPage(),
                  ),
                  GoRoute(
                    path: 'app-settings',
                    builder: (_, _) => const AppSettingsPage(),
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
      // AI Chat là màn toàn màn hình (không có thanh tab), mở từ nhiều nơi.
      GoRoute(
        path: AppRoute.chat,
        builder: (_, state) => AiChatPage(
          initialPrompt: state.uri.queryParameters['prompt'],
          openHistory: state.uri.queryParameters['history'] == 'true',
        ),
      ),
      GoRoute(
        path: AppRoute.chartResult,
        builder: (_, state) =>
            ChartResultPage(openInterpretationOnArrival: state.extra == true),
      ),
      // Tuệ Chỉ AI là luồng toàn màn hình (không có thanh tab).
      GoRoute(
        path: AppRoute.palm,
        builder: (_, _) => const PalmStartPage(),
        routes: [
          GoRoute(path: 'camera', builder: (_, _) => const PalmCameraPage()),
          GoRoute(path: 'review', builder: (_, _) => const PalmReviewPage()),
          GoRoute(path: 'scan', builder: (_, _) => const PalmScanPage()),
          GoRoute(path: 'history', builder: (_, _) => const PalmHistoryPage()),
          GoRoute(
            path: 'result/:scanId',
            builder: (_, state) =>
                PalmResultPage(scanId: state.pathParameters['scanId'] ?? ''),
          ),
          GoRoute(
            path: 'moles/:scanId',
            builder: (_, state) =>
                PalmMolePage(scanId: state.pathParameters['scanId'] ?? ''),
            routes: [
              GoRoute(
                path: 'result',
                builder: (_, state) => PalmMoleResultPage(
                  scanId: state.pathParameters['scanId'] ?? '',
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'audio/:scanId',
            builder: (_, state) =>
                PalmAudioPage(scanId: state.pathParameters['scanId'] ?? ''),
          ),
          GoRoute(path: 'scan', builder: (_, _) => const PalmScanPage()),
        ],
      ),
      // Kinh Dịch là luồng toàn màn hình; khách vẫn gieo và tra quẻ được.
      GoRoute(
        path: AppRoute.kinhDich,
        builder: (_, state) => KdHubPage(
          initialTab: KdHubTab.fromKey(state.uri.queryParameters['tab']),
        ),
        routes: [
          GoRoute(path: 'result', builder: (_, _) => const KdResultPage()),
          GoRoute(
            path: 'hexagram/:id',
            builder: (_, state) => KdHexagramPage(
              hexagramId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
            ),
          ),
        ],
      ),
      // Phong Thủy: các phần đo hướng, 9 góc, phòng, lỗi bố cục miễn phí cho cả
      // khách; đăng nhập khi nhận tư vấn AI.
      GoRoute(
        path: AppRoute.phongThuy,
        builder: (_, state) => PtHubPage(
          initialPart: PtHubPart.fromKey(state.uri.queryParameters['part']),
        ),
      ),
      GoRoute(
        path: AppRoute.interpretation,
        builder: (_, _) => const InterpretationPage(),
      ),
      GoRoute(path: AppRoute.reading, builder: (_, _) => const ReadingPage()),
    ],
  );
  ref.listen(authControllerProvider, (_, _) => router.refresh());
  ref.listen(onboardingSeenProvider, (_, _) => router.refresh());
  ref.onDispose(router.dispose);
  return router;
});
