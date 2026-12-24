import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/app/router/app_shell.dart';
import 'package:tuvicuatoi/app/router/branch_navigation_history.dart';
import 'package:tuvicuatoi/core/widgets/heritage/heritage_tab_bar.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';

class _GuestAuth extends AuthController {
  @override
  Future<AuthSession?> build() async => null;
}

/// Router rút gọn có cùng cấu trúc 4 nhánh với app thật, trang là bản giả.
GoRouter _router() => GoRouter(
  initialLocation: AppRoute.home,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => AppShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(
          navigatorKey: appBranchNavigatorKeys[0],
          routes: [
            GoRoute(
              path: AppRoute.home,
              builder: (_, _) => const Text('PAGE-HOME'),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: appBranchNavigatorKeys[1],
          routes: [
            GoRoute(
              path: AppRoute.dailyFortune,
              builder: (_, _) => const Text('PAGE-DAILY'),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: appBranchNavigatorKeys[2],
          routes: [
            GoRoute(
              path: AppRoute.horoscope,
              builder: (_, _) => const Text('PAGE-HOROSCOPE'),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: appBranchNavigatorKeys[3],
          routes: [
            GoRoute(
              path: AppRoute.wallet,
              builder: (_, _) => const Text('PAGE-WALLET'),
              routes: [
                GoRoute(
                  path: 'packages',
                  builder: (_, _) => const Text('PAGE-PACKAGES'),
                ),
              ],
            ),
            GoRoute(
              path: AppRoute.profile,
              builder: (_, _) => const Text('PAGE-PROFILE'),
              routes: [
                GoRoute(
                  path: 'personal',
                  builder: (_, _) => const Text('PAGE-PERSONAL'),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

Widget _app(GoRouter router) => ProviderScope(
  overrides: [authControllerProvider.overrideWith(_GuestAuth.new)],
  child: MaterialApp.router(routerConfig: router),
);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('thanh tab có đúng 4 tab theo thiết kế v15', (tester) async {
    await tester.pumpWidget(_app(_router()));
    await _settle(tester);

    expect(find.byType(HeritageTabBar), findsOneWidget);
    for (final label in ['Trang Chủ', 'Lịch Ngày', 'Sổ & AI', 'Ví & Tôi']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('PAGE-HOME'), findsOneWidget);
    final selected = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .where((s) => s.properties.selected == true)
        .map((s) => s.properties.label);
    expect(selected, ['Trang Chủ']);
  });

  testWidgets('chạm tab chuyển đúng trang', (tester) async {
    await tester.pumpWidget(_app(_router()));
    await _settle(tester);

    await tester.tap(find.text('Lịch Ngày'));
    await _settle(tester);
    expect(find.text('PAGE-DAILY'), findsOneWidget);

    await tester.tap(find.text('Sổ & AI'));
    await _settle(tester);
    expect(find.text('PAGE-HOROSCOPE'), findsOneWidget);

    await tester.tap(find.text('Trang Chủ'));
    await _settle(tester);
    expect(find.text('PAGE-HOME'), findsOneWidget);
  });

  testWidgets(
    'khách chạm "Ví & Tôi" thì được mời đăng nhập, không chuyển tab',
    (tester) async {
      await tester.pumpWidget(_app(_router()));
      await _settle(tester);

      await tester.tap(find.text('Ví & Tôi'));
      await _settle(tester);
      expect(find.text('Bạn cần đăng nhập'), findsOneWidget);
      expect(find.text('PAGE-WALLET'), findsNothing);
      expect(find.text('PAGE-HOME'), findsOneWidget);
    },
  );

  testWidgets('thanh tab ẩn ở màn chi tiết, hiện lại ở màn gốc của tab', (
    tester,
  ) async {
    final router = _router();
    await tester.pumpWidget(_app(router));
    await _settle(tester);

    router.go('${AppRoute.wallet}/packages');
    await _settle(tester);
    expect(find.text('PAGE-PACKAGES'), findsOneWidget);
    expect(find.byType(HeritageTabBar), findsNothing);

    router.go(AppRoute.wallet);
    await _settle(tester);
    expect(find.text('PAGE-WALLET'), findsOneWidget);
    expect(find.byType(HeritageTabBar), findsOneWidget);

    // Màn con của hồ sơ (vd. thông tin cá nhân) cũng ẩn thanh tab.
    router.go(AppRoute.personalProfile);
    await _settle(tester);
    expect(find.byType(HeritageTabBar), findsNothing);
  });

  testWidgets('thanh tab ẩn khi bàn phím đang mở', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(viewInsets: EdgeInsets.only(bottom: 300)),
        child: _app(_router()),
      ),
    );
    await _settle(tester);
    expect(find.byType(HeritageTabBar), findsNothing);
  });
}
