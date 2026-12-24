import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/core/avatar/avatar_frame.dart';
import 'package:tuvicuatoi/features/auth/data/auth_repository.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/profile/data/profile_repository.dart';
import 'package:tuvicuatoi/features/profile/domain/saved_avatar_frame.dart';
import 'package:tuvicuatoi/features/profile/presentation/avatar_frame_page.dart';
import 'package:tuvicuatoi/features/profile/presentation/providers/avatar_frame_providers.dart';
import 'package:tuvicuatoi/features/profile/presentation/widgets/avatar_frame_card.dart';

import '../daily_fortune/daily_page_harness.dart';

class _FakeRepo extends ProfileRepository {
  _FakeRepo() : super(Dio());
  final saved = <AvatarFrame>[];
  Object? failure;

  /// Nếu đặt, lời gọi lưu chờ tới khi hoàn tất (giả lập mạng chậm).
  Completer<void>? gate;

  @override
  Future<SavedAvatarFrame> updateAvatarFrame(AvatarFrame frame) async {
    saved.add(frame);
    await gate?.future;
    if (failure != null) throw failure!;
    return (frameId: frame.id, unlocked: true);
  }
}

AuthSession _session({bool unlocked = false, String frameId = 'default'}) =>
    AuthSession(
      token: 't',
      user: AuthUser(
        id: 'u1',
        email: 'a@b.vn',
        fullName: 'Tùng',
        coinBalance: 10,
        isPremium: false,
        role: 'member',
        authProvider: 'credentials',
        avatarFrameId: frameId,
        hasUnlockedAvatarFrames: unlocked,
      ),
    );

late _FakeRepo _repo;
late ProviderContainer _container;

Future<void> _pump(WidgetTester tester, AuthSession session) async {
  tester.view.physicalSize = const Size(362, 1500) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _repo = _FakeRepo();
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(
        path: '/start',
        builder: (_, _) => Scaffold(
          body: Center(
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => context.push(AppRoute.avatarFrame),
                child: const Text('MỞ'),
              ),
            ),
          ),
        ),
      ),
      GoRoute(
        path: AppRoute.avatarFrame,
        builder: (_, _) => const AvatarFramePage(),
      ),
      GoRoute(
        path: AppRoute.coinPackages,
        builder: (_, _) => const Scaffold(body: Text('TRANG GÓI')),
      ),
    ],
  );
  final overrides = <Override>[
    authControllerProvider.overrideWith(() => FakeAuth(session)),
    profileRepositoryProvider.overrideWithValue(_repo),
  ];
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  _container = ProviderScope.containerOf(
    tester.element(find.byType(Scaffold).first),
  );
  await tester.runAsync(() => _container.read(authControllerProvider.future));
  await tester.tap(find.text('MỞ'));
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _end(WidgetTester tester) => tester.pumpWidget(const SizedBox());

Future<void> _tapFrame(WidgetTester tester, AvatarFrame frame) async {
  final card = find.widgetWithText(AvatarFrameCard, frame.title);
  await tester.ensureVisible(card);
  await tester.tap(card);
  await tester.pump();
}

void main() {
  testWidgets(
    'chưa mở khoá: 1 khung ĐÃ MỞ, 3 khung VIP, đang ở khung mặc định',
    (tester) async {
      await _pump(tester, _session());
      expect(find.byType(AvatarFrameCard), findsNWidgets(4));
      expect(find.text('ĐÃ MỞ'), findsOneWidget);
      expect(find.text('VIP'), findsNWidgets(3));
      expect(find.text('Đã đồng bộ'), findsOneWidget);
      expect(find.text('Đang đeo'), findsOneWidget);
      expect(find.textContaining('Đang Đeo Khung'), findsOneWidget);
      await _end(tester);
    },
  );

  testWidgets('chưa mở khoá: xem thử khung VIP, nút cuối dẫn tới trang gói', (
    tester,
  ) async {
    await _pump(tester, _session());
    await _tapFrame(tester, AvatarFrame.nghe);

    expect(find.text('Chưa áp dụng'), findsOneWidget);
    expect(find.text('Mở Khóa Bộ Khung VIP'), findsOneWidget);
    expect(find.textContaining('Khung VIP · cần mở khóa'), findsOneWidget);

    await tester.ensureVisible(find.text('Mở Khóa Bộ Khung VIP'));
    await tester.tap(find.text('Mở Khóa Bộ Khung VIP'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('TRANG GÓI'), findsOneWidget);
    expect(_repo.saved, isEmpty);
    await _end(tester);
  });

  testWidgets('đã mở khoá: mọi khung ĐÃ MỞ; áp dụng lưu và cập nhật phiên', (
    tester,
  ) async {
    await _pump(tester, _session(unlocked: true));
    expect(find.text('ĐÃ MỞ'), findsNWidgets(4));
    expect(find.text('VIP'), findsNothing);

    await _tapFrame(tester, AvatarFrame.clouds);
    expect(find.text('Áp Dụng Khung "Mây Đỏ Cung Đình"'), findsOneWidget);

    await tester.ensureVisible(find.textContaining('Áp Dụng Khung'));
    await tester.tap(find.textContaining('Áp Dụng Khung'));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(_repo.saved, [AvatarFrame.clouds]);
    expect(
      _container.read(authControllerProvider).value?.user.avatarFrameId,
      'avatar_clouds',
    );
    expect(find.byType(AvatarFramePage), findsNothing);
    await _end(tester);
  });

  testWidgets('lưu lỗi: ở lại trang, hiện thông báo và không đổi khung', (
    tester,
  ) async {
    await _pump(tester, _session(unlocked: true));
    _repo.failure = const AuthException('Máy chủ bận');
    await _tapFrame(tester, AvatarFrame.pearl);
    await tester.ensureVisible(find.textContaining('Áp Dụng Khung'));
    await tester.tap(find.textContaining('Áp Dụng Khung'));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(AvatarFramePage), findsOneWidget);
    expect(find.text('Máy chủ bận'), findsOneWidget);
    expect(
      _container.read(authControllerProvider).value?.user.avatarFrameId,
      'default',
    );
    await _end(tester);
  });

  testWidgets('khung đã lưu khác mặc định được đánh dấu "Đang đeo"', (
    tester,
  ) async {
    await _pump(tester, _session(unlocked: true, frameId: 'avatar_nghe'));
    expect(find.text('Đang đeo'), findsOneWidget);
    expect(find.text('Linh Nghê Hộ Mệnh'), findsWidgets);
    expect(find.text('Đã đồng bộ'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('rời trang khi đang lưu: phiên vẫn nhận khung mới', (
    tester,
  ) async {
    await _pump(tester, _session(unlocked: true));
    // Máy chủ trả chậm để có thể rời trang giữa lúc đang lưu.
    final gate = Completer<void>();
    _repo.gate = gate;
    await _tapFrame(tester, AvatarFrame.nghe);
    await tester.ensureVisible(find.textContaining('Áp Dụng Khung'));
    await tester.tap(find.textContaining('Áp Dụng Khung'));
    await tester.pump();

    // Đang lưu: nút quay lại không thoát được.
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pump();
    expect(find.byType(AvatarFramePage), findsOneWidget);
    expect(find.text('Đang áp dụng…'), findsOneWidget);

    gate.complete();
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      _container.read(authControllerProvider).value?.user.avatarFrameId,
      'avatar_nghe',
    );
    await _end(tester);
  });

  test('avatar không dựng lại khi chỉ Xu hoặc hồ sơ khác đổi', () async {
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(() => FakeAuth(_session())),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authControllerProvider.future);
    var identityChanges = 0;
    var frameChanges = 0;
    container.listen(avatarIdentityProvider, (_, _) => identityChanges++);
    container.listen(currentAvatarFrameProvider, (_, _) => frameChanges++);

    container.read(authControllerProvider.notifier).applyCoinBalance(500);
    await Future<void>.delayed(Duration.zero);
    expect(identityChanges, 0);
    expect(frameChanges, 0);

    container
        .read(authControllerProvider.notifier)
        .applyAvatarUrl('https://x/y.jpg');
    await Future<void>.delayed(Duration.zero);
    expect(identityChanges, 1);
    expect(frameChanges, 0);
  });
}
