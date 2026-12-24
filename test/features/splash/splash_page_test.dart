import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/onboarding/presentation/controllers/onboarding_seen_controller.dart';
import 'package:tuvicuatoi/features/splash/presentation/controllers/startup_steps.dart';
import 'package:tuvicuatoi/features/splash/presentation/splash_page.dart';

/// Phiên đăng nhập chưa xong: mô phỏng mạng chậm.
class _PendingAuth extends AuthController {
  @override
  Future<AuthSession?> build() => Completer<AuthSession?>().future;
}

class _PendingOnboarding extends OnboardingSeenController {
  @override
  Future<bool> build() => Completer<bool>().future;
}

class _ReadyAuth extends AuthController {
  @override
  Future<AuthSession?> build() async => null;
}

class _ReadyOnboarding extends OnboardingSeenController {
  _ReadyOnboarding(this.seen);
  final bool seen;
  @override
  Future<bool> build() async => seen;
}

Widget _app(GoRouter router, List overrides) => ProviderScope(
  overrides: [...overrides],
  child: MaterialApp.router(routerConfig: router),
);

GoRouter _router() => GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const SplashPage()),
    GoRoute(
      path: AppRoute.onboarding,
      builder: (_, _) => const Text('ONBOARDING'),
    ),
    GoRoute(path: AppRoute.welcome, builder: (_, _) => const Text('WELCOME')),
    GoRoute(path: AppRoute.login, builder: (_, _) => const Text('LOGIN')),
  ],
);

void main() {
  group('StartupSteps', () {
    test('tiến độ tối thiểu tăng theo từng bước xong', () {
      const none = StartupSteps(onboardingReady: false, sessionReady: false);
      const half = StartupSteps(onboardingReady: true, sessionReady: false);
      const all = StartupSteps(onboardingReady: true, sessionReady: true);
      expect(none.floor, lessThan(half.floor));
      expect(half.floor, lessThan(all.floor));
      expect(all.floor, closeTo(1, 1e-9));
      expect(none.isDone, isFalse);
      expect(all.isDone, isTrue);
    });

    test(
      'provider phản ánh đúng việc phiên và onboarding đã xong chưa',
      () async {
        final pending = ProviderContainer(
          overrides: [
            authControllerProvider.overrideWith(_PendingAuth.new),
            onboardingSeenProvider.overrideWith(_PendingOnboarding.new),
          ],
        );
        addTearDown(pending.dispose);
        expect(pending.read(startupStepsProvider).isDone, isFalse);

        final ready = ProviderContainer(
          overrides: [
            authControllerProvider.overrideWith(_ReadyAuth.new),
            onboardingSeenProvider.overrideWith(() => _ReadyOnboarding(true)),
          ],
        );
        addTearDown(ready.dispose);
        await ready.read(authControllerProvider.future);
        await ready.read(onboardingSeenProvider.future);
        expect(ready.read(startupStepsProvider).isDone, isTrue);
      },
    );
  });

  group('SplashPage', () {
    final pendingOverrides = [
      authControllerProvider.overrideWith(_PendingAuth.new),
      onboardingSeenProvider.overrideWith(_PendingOnboarding.new),
    ];

    testWidgets('hiện nhận diện và tiến độ, chưa hiện lối tắt', (tester) async {
      await tester.pumpWidget(_app(_router(), pendingOverrides));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Tử Vi & Tuệ Chỉ'), findsOneWidget);
      expect(find.text('HỆ SINH THÁI DI SẢN VIỆT'), findsOneWidget);
      expect(find.text('ĐANG KHỞI TẠO THIÊN BÀN'), findsOneWidget);
      expect(find.textContaining('%'), findsOneWidget);
      final fade = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
      expect(fade.opacity, 0);
    });

    testWidgets('tiến độ tăng dần theo thời gian nhưng chưa tới 100%', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_router(), pendingOverrides));
      String percent() => tester
          .widget<Text>(find.textContaining('%'))
          .data!
          .replaceAll('%', '');
      await tester.pump(const Duration(milliseconds: 200));
      final early = int.parse(percent());
      await tester.pump(const Duration(seconds: 2));
      final later = int.parse(percent());
      expect(later, greaterThan(early));
      await tester.pump(const Duration(seconds: 7));
      expect(int.parse(percent()), lessThan(100));
    });

    testWidgets('khởi động chậm thì hiện lối tắt đăng nhập', (tester) async {
      final router = _router();
      await tester.pumpWidget(_app(router, pendingOverrides));
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
        1,
      );

      await tester.tap(find.text('Đăng nhập ngay'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('LOGIN'), findsOneWidget);
    });

    testWidgets('"Khởi Hành Bản Mệnh" mở onboarding khi chưa xem', (
      tester,
    ) async {
      final router = _router();
      await tester.pumpWidget(_app(router, pendingOverrides));
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Khởi Hành Bản Mệnh'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('ONBOARDING'), findsOneWidget);
    });

    testWidgets('lối tắt không nhận chạm khi chưa hiện', (tester) async {
      final router = _router();
      await tester.pumpWidget(_app(router, pendingOverrides));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Đăng nhập ngay'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('LOGIN'), findsNothing);
      expect(find.byType(SplashPage), findsOneWidget);
    });

    testWidgets('"Khởi Hành" đi thẳng màn chào nếu đã xem onboarding', (
      tester,
    ) async {
      final router = _router();
      await tester.pumpWidget(
        _app(router, [
          authControllerProvider.overrideWith(_PendingAuth.new),
          onboardingSeenProvider.overrideWith(() => _ReadyOnboarding(true)),
        ]),
      );
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Khởi Hành Bản Mệnh'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('WELCOME'), findsOneWidget);
    });
  });
}
