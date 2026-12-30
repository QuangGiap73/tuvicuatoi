import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/features/home/presentation/home_page.dart';

import 'home_test_harness.dart';

late GoRouter _router;

Future<void> _pumpHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390 * 2, 1500 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: HomePage()),
      ),
      GoRoute(
        path: AppRoute.phongThuy,
        builder: (_, _) => const Scaffold(body: Text('trang Phong Thủy')),
      ),
      GoRoute(
        path: AppRoute.kinhDich,
        builder: (_, _) => const Scaffold(body: Text('trang Kinh Dịch')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: homeOverrides(session: fakeSession()),
      child: MaterialApp.router(routerConfig: _router),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
}

void main() {
  testWidgets('bấm ô Kinh Dịch ở 5 trụ cột mở trang Kinh Dịch', (tester) async {
    await _pumpHome(tester);
    await tester.ensureVisible(find.text('Kinh Dịch'));
    // Chữ nằm dưới lớp ảnh bìa của thẻ nên điểm chạm rơi vào thẻ, đúng như người dùng bấm.
    await tester.tap(find.text('Kinh Dịch'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('trang Kinh Dịch'), findsOneWidget);
    expect(_router.state.uri.path, AppRoute.kinhDich);
    await _unmount(tester);
  });

  testWidgets('bấm ô Phong Thủy ở 5 trụ cột mở trang Phong Thủy', (
    tester,
  ) async {
    await _pumpHome(tester);
    await tester.ensureVisible(find.text('Phong Thủy'));
    await tester.tap(find.text('Phong Thủy'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('trang Phong Thủy'), findsOneWidget);
    expect(_router.state.uri.path, AppRoute.phongThuy);
    await _unmount(tester);
  });
}
