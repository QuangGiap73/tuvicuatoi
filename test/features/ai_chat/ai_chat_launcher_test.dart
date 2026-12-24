import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/features/ai_chat/data/ai_chat_launcher_preference_store.dart';
import 'package:tuvicuatoi/features/ai_chat/presentation/state/ai_chat_launcher_suppression.dart';
import 'package:tuvicuatoi/features/ai_chat/presentation/widgets/global_ai_chat_launcher.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';

import '../daily_fortune/daily_page_harness.dart';

class _Store implements AiChatLauncherPreferenceStore {
  _Store(this.visible);
  bool visible;
  @override
  Future<bool> readVisible() async => visible;
  @override
  Future<void> writeVisible(bool value) async => visible = value;
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  bool signedIn = true,
  bool visible = true,
}) async {
  tester.view.physicalSize = const Size(390 * 2, 800 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('TRANG CHỦ')),
      ),
      GoRoute(
        path: AppRoute.chat,
        builder: (_, _) => const Scaffold(body: Text('TRANG CHAT')),
      ),
      GoRoute(
        path: AppRoute.login,
        builder: (_, _) => const Scaffold(body: Text('TRANG ĐĂNG NHẬP')),
      ),
    ],
  );
  final overrides = <Override>[
    appRouterProvider.overrideWithValue(router),
    authControllerProvider.overrideWith(
      () => FakeAuth(signedIn ? fakeSession() : null),
    ),
    aiChatLauncherPreferenceStoreProvider.overrideWithValue(_Store(visible)),
  ];
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        routerConfig: router,
        builder: (context, child) =>
            GlobalAiChatLauncher(child: child ?? const SizedBox.shrink()),
      ),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return ProviderScope.containerOf(
    tester.element(find.byType(GlobalAiChatLauncher)),
  );
}

void main() {
  testWidgets('đăng nhập: hiện ấn sen kèm nhãn "Cố Vấn AI", chạm mở chat', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Cố Vấn AI'), findsOneWidget);
    await tester.tap(find.text('Cố Vấn AI'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('TRANG CHAT'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('khách hoặc đã tắt trong cài đặt thì không hiện', (tester) async {
    await _pump(tester, signedIn: false);
    expect(find.text('Cố Vấn AI'), findsNothing);
    await tester.pumpWidget(const SizedBox());

    await _pump(tester, visible: false);
    expect(find.text('Cố Vấn AI'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('ẩn khi có bảng khác mở và hiện lại khi đóng', (tester) async {
    final container = await _pump(tester);
    final suppression = container.read(
      aiChatLauncherSuppressionProvider.notifier,
    );

    suppression.acquire();
    await tester.pump();
    expect(find.text('Cố Vấn AI'), findsNothing);

    suppression.release();
    await tester.pump();
    expect(find.text('Cố Vấn AI'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('kéo để di chuyển, chạm hai lần về vị trí mặc định', (
    tester,
  ) async {
    await _pump(tester);
    final start = tester.getTopLeft(find.byType(GlobalAiChatLauncher).first);
    expect(start, Offset.zero);
    final seal = find.text('Cố Vấn AI');
    final before = tester.getCenter(seal);

    await tester.drag(seal, const Offset(-120, -150));
    await tester.pump();
    final moved = tester.getCenter(seal);
    expect(moved.dx, lessThan(before.dx - 100));
    expect(moved.dy, lessThan(before.dy - 100));

    await tester.tap(seal);
    await tester.pump(const Duration(milliseconds: 40));
    await tester.tap(seal);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.getCenter(find.text('Cố Vấn AI')), before);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('chỉ huy hiệu ✦ chuyển động, ấn và nhãn không bị dựng lại', (
    tester,
  ) async {
    await _pump(tester);
    final rebuilt = <String>{};
    debugOnRebuildDirtyWidget = (element, builtOnce) =>
        rebuilt.add(element.widget.runtimeType.toString());
    addTearDown(() => debugOnRebuildDirtyWidget = null);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    debugOnRebuildDirtyWidget = null;

    expect(
      rebuilt.intersection({'_LotusSeal', '_NamePlaque', '_ChatAiPill'}),
      isEmpty,
      reason: 'dựng lại thừa: $rebuilt',
    );
    await tester.pumpWidget(const SizedBox());
  });
}
