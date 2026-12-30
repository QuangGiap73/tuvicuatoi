import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'dart:ui' show Tristate;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/app/router/auth_route_policy.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/core/widgets/heritage/falling_petals.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kd_hexagram_store.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kinh_dich_repository.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_error.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_hexagram.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_reading.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/pages/kd_hub_page.dart';
import 'kd_cast_flow_fakes.dart' show expectAccessible;
import 'package:tuvicuatoi/features/kinh_dich/state/kd_hub_state.dart';

import 'kd_fixtures.dart';
import 'kd_memory_store.dart';

class _Auth extends AuthController {
  _Auth(this.user);
  final AuthUser? user;

  @override
  Future<AuthSession?> build() async =>
      user == null ? null : AuthSession(token: 't', user: user!);
}

/// Bộ giả: chỉ thư viện 64 quẻ; mọi lệnh khác (kể cả trừ Xu) đều không dùng.
class _FakeRepo extends KinhDichRepository {
  _FakeRepo() : super(Dio());

  /// Số lần tải thư viện đã thất bại trước khi thành công.
  int failures = 0;
  int calls = 0;

  @override
  Future<List<KdHexagram>> hexagrams({CancelToken? cancelToken}) async {
    calls++;
    if (failures > 0) {
      failures--;
      throw KdException.of(KdErrorKind.offline);
    }
    return kdLibrary().all;
  }

  @override
  Future<KdReadingPage> readings({
    String? domain,
    String? method,
    String? query,
    int page = 1,
    int pageSize = 20,
    CancelToken? cancelToken,
  }) async => const KdReadingPage(
    items: [],
    total: 0,
    totalAll: 0,
    page: 1,
    pageSize: 20,
  );
}

const _user = AuthUser(
  id: 'u1',
  email: 'a@example.com',
  fullName: 'Nguyễn Hoàng Tùng',
  coinBalance: 0,
  isPremium: false,
  role: 'member',
  authProvider: 'credentials',
);

late _FakeRepo _repo;
late GoRouter _router;

Future<void> _pump(
  WidgetTester tester, {
  AuthUser? user,
  String location = '/',
  Size size = const Size(390, 800),
  double textScale = 1,
  int libraryFailures = 0,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _repo = _FakeRepo()..failures = libraryFailures;
  _router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: '/',
        builder: (_, state) => KdHubPage(
          initialTab: KdHubTab.fromKey(state.uri.queryParameters['tab']),
        ),
      ),
      GoRoute(
        path: '/login',
        builder: (_, state) =>
            Scaffold(body: Text('đăng nhập ${state.uri.queryParameters}')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => _Auth(user)),
        kinhDichRepositoryProvider.overrideWithValue(_repo),
        kdHexagramStoreProvider.overrideWithValue(MemoryKdHexagramStore()),
      ],
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp.router(routerConfig: _router),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('mở ở tab Gieo Quẻ, có đủ 3 tab', (tester) async {
    await _pump(tester);
    for (final tab in KdHubTab.values) {
      expect(find.text(tab.label), findsOneWidget);
    }
    expect(find.text('NIỆM SỰ CẦN HỎI'), findsOneWidget);
    expect(_repo.calls, 0, reason: 'chưa mở tab 64 Quẻ thì chưa tải');
    await _unmount(tester);
  });

  testWidgets(
    'tab 64 Quẻ tải thư viện một lần, đổi tab qua lại không tải lại',
    (tester) async {
      await _pump(tester);
      await tester.tap(find.text('64 Quẻ'));
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('Hiển thị 64 / 64 quẻ'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pump();
      expect(find.text('Phòng Gieo Quẻ'), findsOneWidget);
      await tester.tap(find.text('64 Quẻ'));
      await tester.pump();
      expect(find.textContaining('Hiển thị 64 / 64 quẻ'), findsOneWidget);
      expect(_repo.calls, 1);
      await _unmount(tester);
    },
  );

  testWidgets('thư viện lỗi mạng: báo lỗi, bấm "Thử lại" thì tải được', (
    tester,
  ) async {
    await _pump(tester, location: '/?tab=thu-vien', libraryFailures: 1);
    await tester.pump();
    expect(find.text('Chưa tải được thư viện quẻ'), findsOneWidget);
    expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Hiển thị 64 / 64 quẻ'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('khách ở Sổ Quẻ: được mời đăng nhập và quay lại đúng tab', (
    tester,
  ) async {
    await _pump(tester, location: '/?tab=so');
    expect(find.text('Đăng nhập để xem sổ quẻ'), findsOneWidget);
    await tester.tap(find.text('Đăng nhập').last);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('/kinh-dich?tab=so'),
      findsOneWidget,
      reason: 'địa chỉ quay lại được giữ trong ?redirect',
    );
    await _unmount(tester);
  });

  testWidgets('đã đăng nhập: Sổ Quẻ không đòi đăng nhập', (tester) async {
    await _pump(tester, user: _user, location: '/?tab=so');
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.text('Đăng nhập để xem sổ quẻ'), findsNothing);
    expect(find.text('Sổ quẻ còn trống'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('đường dẫn ?tab= chọn đúng tab, giá trị lạ về Gieo Quẻ', (
    tester,
  ) async {
    await _pump(tester, location: '/?tab=khong-co');
    expect(find.text('NIỆM SỰ CẦN HỎI'), findsOneWidget);
    await _unmount(tester);
    expect(KdHubTab.fromKey('so'), KdHubTab.journal);
    expect(KdHubTab.fromKey(null), KdHubTab.cast);
  });

  for (final width in [288.0, 320.0, 412.0]) {
    testWidgets('không tràn ở ${width.toInt()}px, chữ lớn 1.6×', (
      tester,
    ) async {
      await _pump(tester, size: Size(width, 700), textScale: 1.6);
      expect(tester.takeException(), isNull, reason: 'phòng gieo $width');
      for (final tab in [KdHubTab.library, KdHubTab.journal]) {
        await tester.tap(find.text(tab.label));
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '${tab.label} $width');
        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pump();
      }
      await _unmount(tester);
    });
  }

  testWidgets(
    'Sổ Quẻ là màn riêng: không có hàng nút, quay lại về Phòng Gieo Quẻ',
    (tester) async {
      await _pump(tester);
      await tester.tap(find.text('Sổ Quẻ'));
      await tester.pump();
      await tester.pump();
      expect(
        find.text('Gieo Quẻ'),
        findsNothing,
        reason: 'không còn hàng 3 nút',
      );
      expect(find.text('Phòng Gieo Quẻ'), findsNothing);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pump();
      expect(find.text('Phòng Gieo Quẻ'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets('vào thẳng 64 Quẻ từ đường dẫn: màn riêng, không có hàng nút', (
    tester,
  ) async {
    await _pump(tester, location: '/?tab=thu-vien');
    expect(find.text('Thư Viện 64 Quẻ'), findsOneWidget);
    expect(find.text('Sổ Quẻ'), findsNothing);
    await _unmount(tester);
  });

  // Hoa rơi bắt cả danh sách vẽ lại ~30 lần/giây; hai danh sách dài này đã nặng
  // khi cuộn nên không bật (đã đo trên máy ảo: máy nóng, tốn pin vô ích).
  for (final tab in ['thu-vien', 'so']) {
    testWidgets('màn danh sách dài ($tab) không có hoa rơi', (tester) async {
      await _pump(tester, user: _user, location: '/?tab=$tab');
      await tester.pump();
      await tester.pump();
      expect(find.byType(FallingPetals), findsNothing);
      await _unmount(tester);
    });
  }

  testWidgets('thanh tab đọc được bằng trình đọc màn hình', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    final node = tester.getSemantics(find.bySemanticsLabel('Gieo Quẻ'));
    expect(node.flagsCollection.isSelected, Tristate.isTrue);
    final other = tester.getSemantics(find.bySemanticsLabel('64 Quẻ'));
    expect(other.flagsCollection.isSelected, Tristate.isFalse);
    handle.dispose();
    await _unmount(tester);
  });

  test('đường dẫn Kinh Dịch không cần đăng nhập (khách vẫn gieo được)', () {
    expect(AuthRoutePolicy.requiresAuthentication(AppRoute.kinhDich), isFalse);
    expect(AuthRoutePolicy.requiresAuthentication('/palm'), isTrue);
  });

  testWidgets('trợ năng: thư viện 64 quẻ có vùng chạm và nhãn đạt chuẩn', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    await tester.tap(find.text('64 Quẻ'));
    await tester.pump();
    await tester.pump();
    await expectAccessible(tester);
    handle.dispose();
    await _unmount(tester);
  });
}
