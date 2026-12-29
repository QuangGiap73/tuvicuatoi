import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kinh_dich_repository.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/pages/kd_hub_page.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/pages/kd_result_page.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_cast_provider.dart';

import 'kd_cast_flow_fakes.dart';

class RoomAuth extends AuthController {
  @override
  Future<AuthSession?> build() async => null;
}

late FakeKdRepo roomRepo;
late ProviderContainer roomContainer;

Future<void> roomPump(
  WidgetTester tester, {
  Size size = const Size(390, 1000),
  double textScale = 1,
  bool reduceMotion = false,
  List<bool> faces = const [true, false, false], // Dương Âm Âm = 7
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  roomRepo = FakeKdRepo();
  final router = GoRouter(
    initialLocation: AppRoute.kinhDich,
    routes: [
      GoRoute(
        path: AppRoute.kinhDich,
        builder: (_, _) => const KdHubPage(),
        routes: [
          GoRoute(path: 'result', builder: (_, _) => const KdResultPage()),
        ],
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(RoomAuth.new),
        kinhDichRepositoryProvider.overrideWithValue(roomRepo),
        kdRandomProvider.overrideWithValue(ScriptedRandom(faces)),
        kdClockProvider.overrideWithValue(() => DateTime(2026, 3, 1, 9, 30)),
      ],
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
        ),
        child: MaterialApp.router(routerConfig: router),
      ),
    ),
  );
  roomContainer = ProviderScope.containerOf(
    tester.element(find.byType(KdHubPage)),
  );
  await tester.pump();
}

Future<void> roomUnmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> roomToss(WidgetTester tester) async {
  final btn = find.textContaining('Tung 3 đồng xu');
  await tester.ensureVisible(btn);
  await tester.pump();
  await tester.tap(btn);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1200));
}
