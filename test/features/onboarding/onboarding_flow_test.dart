import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/app/app.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/storage/token_storage.dart';
import 'package:tuvicuatoi/features/auth/presentation/pages/login_page.dart';
import 'package:tuvicuatoi/features/auth/presentation/pages/welcome_page.dart';
import 'package:tuvicuatoi/features/auth/data/auth_repository.dart';
import 'package:tuvicuatoi/features/auth/data/user_cache.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/onboarding/data/onboarding_store.dart';
import 'package:tuvicuatoi/features/onboarding/presentation/controllers/onboarding_seen_controller.dart';
import 'package:tuvicuatoi/core/widgets/heritage/heritage_controls.dart';

class _MemoryTokenStorage implements TokenStorage {
  _MemoryTokenStorage({this.token});
  final String? token;
  @override
  Future<void> clear() async {}
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String token) async {}
}

/// Trả về người dùng cố định, không gọi mạng.
class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository() : super(Dio());

  @override
  Future<AuthUser> me() async => const AuthUser(
    id: '1',
    email: 'tung@example.com',
    fullName: 'Tùng',
    coinBalance: 250,
    isPremium: false,
    role: 'user',
    authProvider: 'email',
  );
}

/// Không có bản sao hồ sơ: app phải gọi `me` (cách khởi động cũ).
class _NoUserCache implements UserCache {
  @override
  Future<AuthUser?> read() async => null;
  @override
  Future<void> write(AuthUser user) async {}
  @override
  Future<void> clear() async {}
}

class _MemoryOnboardingStore implements OnboardingStore {
  _MemoryOnboardingStore({this.seen = false});
  bool seen;
  @override
  Future<bool> hasSeen() async => seen;
  @override
  Future<void> markSeen() async => seen = true;
}

Future<void> _pumpApp(
  WidgetTester tester,
  _MemoryOnboardingStore store, {
  bool phoneSize = true,
  bool force = false,
  bool loggedIn = false,
}) async {
  if (phoneSize) {
    // Màn hình điện thoại cao để mọi nút nằm trong vùng nhìn thấy.
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        tokenStorageProvider.overrideWithValue(
          _MemoryTokenStorage(token: loggedIn ? 'token' : null),
        ),
        userCacheProvider.overrideWithValue(_NoUserCache()),
        authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
        onboardingStoreProvider.overrideWithValue(store),
        alwaysShowOnboardingProvider.overrideWithValue(force),
      ],
      child: const TuViCuaToiApp(),
    ),
  );
  await _settle(tester);
}

/// Hoa rơi chạy liên tục nên không dùng `pumpAndSettle` (sẽ không bao giờ yên).
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('lần đầu mở app chưa đăng nhập hiện onboarding bước 1', (
    tester,
  ) async {
    await _pumpApp(tester, _MemoryOnboardingStore());

    expect(find.text('Điều bạn quan tâm nhất hôm nay?'), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);
    expect(find.text('Bỏ qua'), findsOneWidget);
    expect(find.text('Tử Vi Đẩu Số'), findsOneWidget);
    expect(find.byType(WelcomePage), findsNothing);
  });

  group('chế độ ép hiện onboarding (build debug)', () {
    testWidgets('hiện onboarding dù đã xem rồi', (tester) async {
      await _pumpApp(tester, _MemoryOnboardingStore(seen: true), force: true);

      expect(find.text('Điều bạn quan tâm nhất hôm nay?'), findsOneWidget);
      expect(find.byType(WelcomePage), findsNothing);
    });

    testWidgets('hiện onboarding cả khi đã đăng nhập sẵn', (tester) async {
      await _pumpApp(
        tester,
        _MemoryOnboardingStore(seen: true),
        force: true,
        loggedIn: true,
      );

      expect(find.text('Điều bạn quan tâm nhất hôm nay?'), findsOneWidget);
    });

    testWidgets('không ép thì người đã đăng nhập không thấy onboarding', (
      tester,
    ) async {
      await _pumpApp(tester, _MemoryOnboardingStore(), loggedIn: true);

      expect(find.text('Điều bạn quan tâm nhất hôm nay?'), findsNothing);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      final location = container
          .read(appRouterProvider)
          .routeInformationProvider
          .value
          .uri;
      expect(location.path, AppRoute.home);
    });
  });

  testWidgets('đã xem onboarding thì mở thẳng màn chào', (tester) async {
    // Kích thước test mặc định: WelcomePage cũ tràn 1,6px ở khổ 390dp khi dùng
    // font Ahem của môi trường test (font thật không tràn).
    await _pumpApp(
      tester,
      _MemoryOnboardingStore(seen: true),
      phoneSize: false,
    );

    expect(find.byType(WelcomePage), findsOneWidget);
    expect(find.text('Điều bạn quan tâm nhất hôm nay?'), findsNothing);
  });

  testWidgets('"Bỏ qua" nhảy thẳng tới bước 3 và ẩn nút Bỏ qua', (
    tester,
  ) async {
    await _pumpApp(tester, _MemoryOnboardingStore());

    await tester.tap(find.text('Bỏ qua'));
    await _settle(tester);

    expect(find.text('Nhịp Đồng Hành Hằng Ngày'), findsOneWidget);
    expect(find.text('3/3'), findsOneWidget);
    expect(find.text('Khai Mở Trang Chủ'), findsOneWidget);
    // Nút còn giữ chỗ nhưng không hiển thị/không chạm được.
    expect(find.text('Bỏ qua').hitTestable(), findsNothing);
  });

  testWidgets('Tiếp tục / Quay lại di chuyển giữa các bước', (tester) async {
    await _pumpApp(tester, _MemoryOnboardingStore());

    await tester.tap(find.text('Tiếp Tục Hành Trình'));
    await _settle(tester);
    expect(find.text('Hồ Sơ Bản Mệnh'), findsOneWidget);
    expect(find.text('2/3'), findsOneWidget);

    await tester.tap(find.text('Tiếp Tục Hành Trình'));
    await _settle(tester);
    expect(find.text('Nhịp Đồng Hành Hằng Ngày'), findsOneWidget);

    await tester.tap(find.text('Quay lại'));
    await _settle(tester);
    expect(find.text('Hồ Sơ Bản Mệnh'), findsOneWidget);

    await tester.tap(find.text('Quay lại'));
    await _settle(tester);
    expect(find.text('Điều bạn quan tâm nhất hôm nay?'), findsOneWidget);
  });

  testWidgets('chọn ngôn ngữ chưa hỗ trợ báo "sắp hỗ trợ" và giữ tiếng Việt', (
    tester,
  ) async {
    await _pumpApp(tester, _MemoryOnboardingStore());

    await tester.tap(find.text('EN'));
    await tester.pump();

    expect(find.text('Ngôn ngữ này sẽ sớm được hỗ trợ.'), findsOneWidget);
  });

  testWidgets('bước 2: chọn canh giờ hiện nhãn đầy đủ', (tester) async {
    await _pumpApp(tester, _MemoryOnboardingStore());
    await tester.tap(find.text('Tiếp Tục Hành Trình'));
    await _settle(tester);

    expect(find.text('Chạm để chọn canh giờ'), findsOneWidget);
    await tester.tap(find.text('GIỜ SINH (12 CANH GIỜ)'));
    await _settle(tester);
    expect(find.text('Chọn 12 Canh Giờ Sinh'), findsOneWidget);

    await tester.tap(find.text('Mùi 13–15'));
    await tester.pump();
    await tester.tap(find.text('Xác Nhận Giờ Sinh'));
    await _settle(tester);

    expect(find.text('Giờ Mùi (13:00 – 14:59)'), findsOneWidget);
    expect(find.text('Chọn 12 Canh Giờ Sinh'), findsNothing);
  });

  testWidgets('bước 2: chưa chọn ngày thì thẻ bản mệnh nhắc chọn ngày', (
    tester,
  ) async {
    await _pumpApp(tester, _MemoryOnboardingStore());
    await tester.tap(find.text('Tiếp Tục Hành Trình'));
    await _settle(tester);

    expect(
      find.text('Chọn ngày sinh để xem bản mệnh của bạn.'),
      findsOneWidget,
    );
  });

  testWidgets('bước 3: bật/tắt nhắc nhở', (tester) async {
    await _pumpApp(tester, _MemoryOnboardingStore());
    await tester.tap(find.text('Bỏ qua'));
    await _settle(tester);

    final switches = find.byType(HeritageSwitch);
    expect(switches, findsNWidgets(3));
    bool valueAt(int i) => tester.widget<HeritageSwitch>(switches.at(i)).value;

    // Mặc định: Vận khí bật, Giấc mơ bật, Điểm danh tắt.
    expect([valueAt(0), valueAt(1), valueAt(2)], [true, true, false]);

    await tester.tap(switches.at(2));
    await tester.tap(switches.at(0));
    await tester.pump(const Duration(milliseconds: 300));

    expect([valueAt(0), valueAt(1), valueAt(2)], [false, true, true]);
  });

  testWidgets('"Đăng nhập ngay" ghi cờ đã xem và mở màn đăng nhập', (
    tester,
  ) async {
    final store = _MemoryOnboardingStore();
    await _pumpApp(tester, store);

    await tester.tap(find.text('Đăng nhập ngay'));
    await _settle(tester);

    expect(store.seen, isTrue);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    final location = container
        .read(appRouterProvider)
        .routeInformationProvider
        .value
        .uri;
    expect(location.path, AppRoute.login);
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('nút Back hệ thống ở bước 2 quay về bước 1', (tester) async {
    await _pumpApp(tester, _MemoryOnboardingStore());
    await tester.tap(find.text('Tiếp Tục Hành Trình'));
    await _settle(tester);

    await tester.binding.handlePopRoute();
    await _settle(tester);

    expect(find.text('Điều bạn quan tâm nhất hôm nay?'), findsOneWidget);
  });
}
