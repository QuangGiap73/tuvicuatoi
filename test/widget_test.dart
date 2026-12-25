import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/app/app.dart';
import 'package:tuvicuatoi/core/storage/token_storage.dart';
import 'package:tuvicuatoi/features/auth/presentation/pages/login_page.dart';
import 'package:tuvicuatoi/features/auth/domain/password_strength.dart';
import 'package:tuvicuatoi/features/auth/presentation/pages/register_page.dart';
import 'package:tuvicuatoi/features/onboarding/data/onboarding_store.dart';
import 'package:tuvicuatoi/features/onboarding/presentation/controllers/onboarding_seen_controller.dart';

class _MemoryTokenStorage implements TokenStorage {
  String? token;
  @override
  Future<void> clear() async => token = null;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String token) async => this.token = token;
}

class _MemoryOnboardingStore implements OnboardingStore {
  // Các test này kiểm tra luồng sau onboarding nên coi như đã xem.
  @override
  Future<bool> hasSeen() async => true;
  @override
  Future<void> markSeen() async {}
}

Widget _testApp() => ProviderScope(
  overrides: [
    tokenStorageProvider.overrideWithValue(_MemoryTokenStorage()),
    onboardingStoreProvider.overrideWithValue(_MemoryOnboardingStore()),
    // Test chạy ở chế độ debug nên phải tắt chế độ ép hiện onboarding.
    alwaysShowOnboardingProvider.overrideWithValue(false),
  ],
  child: const TuViCuaToiApp(),
);

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var index = 0; index < 5; index++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('unauthenticated users land on the sign-in options', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp());
    await _pumpFrames(tester);
    expect(find.text('Chào Mừng Trở Lại'), findsOneWidget);
    expect(find.text('ĐĂNG NHẬP'), findsOneWidget);
    expect(find.textContaining('Khách'), findsOneWidget);
    expect(find.text('Đăng ký nhanh'), findsNothing);
    expect(find.text('Tiếp tục với Google'), findsOneWidget);
    expect(find.text('Chat AI'), findsNothing);
  });

  testWidgets('AI chat deep link redirects unauthenticated users to login', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp());
    await _pumpFrames(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );

    final router = container.read(appRouterProvider);
    router.go(AppRoute.chat);
    await _pumpFrames(tester);

    final location = router.routeInformationProvider.value.uri;
    expect(location.path, AppRoute.login);
    expect(location.queryParameters['redirect'], AppRoute.chat);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('Đăng Nhập'), findsOneWidget);
    expect(find.text('Chào Mừng Trở Lại'), findsOneWidget);
    expect(find.text('Đăng ký (+100 Xu)'), findsOneWidget);
  });

  testWidgets('mở app: đăng nhập là cửa vào nên không có nút Back', (
    tester,
  ) async {
    await _openLogin(tester);
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
  });

  testWidgets('đăng nhập mở chồng lên màn khác thì có nút Back', (
    tester,
  ) async {
    await _openLogin(tester);
    final router = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(appRouterProvider);
    router.push('${AppRoute.login}?redirect=%2Fchat');
    await _pumpFrames(tester);

    // Chỉ trang nằm trên cùng có nút Back; trang gốc bên dưới vẫn không có.
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
  });

  testWidgets('can navigate from login to registration and back', (
    tester,
  ) async {
    await _openLogin(tester);
    await tester.ensureVisible(find.text('Đăng ký (+100 Xu)'));
    await tester.tap(find.text('Đăng ký (+100 Xu)'));
    await _pumpFrames(tester);
    expect(find.byType(RegisterPage), findsOneWidget);
    expect(find.text('Đăng Ký Tài Khoản'), findsOneWidget);
    expect(find.text('Quà Tân Thủ +100 Xu Hoàng Gia'), findsOneWidget);
    // Thiết kế v15 không có ô xác nhận mật khẩu.
    expect(find.textContaining('Xác nhận mật khẩu'), findsNothing);

    await tester.ensureVisible(find.text('Đăng nhập ngay'));
    await tester.tap(find.text('Đăng nhập ngay'));
    await _pumpFrames(tester);
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('login form validates required fields', (tester) async {
    await _openLogin(tester);
    await tester.ensureVisible(find.text('ĐĂNG NHẬP'));
    await tester.tap(find.text('ĐĂNG NHẬP'));
    await tester.pump();
    expect(find.text('Vui lòng nhập thông tin này'), findsNWidgets(2));
  });

  testWidgets('login password can be revealed', (tester) async {
    await _openLogin(tester);
    TextField password() =>
        tester.widget<TextField>(find.byType(TextField).at(1));
    expect(password().obscureText, isTrue);
    await tester.tap(find.byTooltip('Hiện mật khẩu'));
    await tester.pump();
    expect(password().obscureText, isFalse);
  });

  testWidgets('register validates fields and requires the terms', (
    tester,
  ) async {
    await _openRegister(tester);
    await tester.ensureVisible(find.text('TẠO TÀI KHOẢN & NHẬN 100 XU'));
    await tester.tap(find.text('TẠO TÀI KHOẢN & NHẬN 100 XU'));
    await tester.pump();
    expect(find.text('Vui lòng nhập thông tin này'), findsNWidgets(3));
    expect(
      find.text('Vui lòng đồng ý với Điều khoản để tiếp tục'),
      findsOneWidget,
    );

    await tester.enterText(_registerField(1), 'khong-phai-email');
    await tester.enterText(_registerField(2), 'abc');
    await tester.ensureVisible(find.text('TẠO TÀI KHOẢN & NHẬN 100 XU'));
    await tester.tap(find.text('TẠO TÀI KHOẢN & NHẬN 100 XU'));
    await tester.pump();
    expect(find.text('Email chưa đúng định dạng'), findsOneWidget);
    expect(find.text('Mật khẩu cần ít nhất 8 ký tự'), findsOneWidget);

    // Đồng ý điều khoản thì lời nhắc biến mất.
    await tester.tap(find.bySemanticsLabel('Đồng ý với Điều khoản Sử dụng'));
    await tester.pump();
    expect(
      find.text('Vui lòng đồng ý với Điều khoản để tiếp tục'),
      findsNothing,
    );
  });

  testWidgets('password strength only appears after typing', (tester) async {
    await _openRegister(tester);
    final password = _registerField(2);

    expect(find.textContaining('/4'), findsNothing);
    await tester.enterText(password, 'Abc123!@');
    await tester.pump();
    expect(find.text('Rất mạnh · 4/4'), findsOneWidget);

    await tester.enterText(password, 'abc');
    await tester.pump();
    expect(find.text('Yếu · 0/4'), findsOneWidget);

    await tester.enterText(password, '');
    await tester.pump();
    expect(find.textContaining('/4'), findsNothing);
  });

  test('passwordStrengthScore counts length, uppercase, digit and symbol', () {
    expect(passwordStrengthScore('abc'), 0);
    expect(passwordStrengthScore('abcdefgh'), 1);
    expect(passwordStrengthScore('Abcdefgh'), 2);
    expect(passwordStrengthScore('Abcdefg1'), 3);
    expect(passwordStrengthScore('Abc123!@'), 4);
  });
}

/// Ô nhập thứ [index] của trang đăng ký (trang đăng nhập có thể còn nằm dưới
/// ngăn xếp điều hướng).
Finder _registerField(int index) => find
    .descendant(of: find.byType(RegisterPage), matching: find.byType(TextField))
    .at(index);

Future<void> _openLogin(WidgetTester tester) async {
  await tester.pumpWidget(_testApp());
  await _pumpFrames(tester);
  // Chưa đăng nhập, đã xem onboarding: app mở thẳng màn đăng nhập.
  expect(find.byType(LoginPage), findsOneWidget);
}

Future<void> _openRegister(WidgetTester tester) async {
  await _openLogin(tester);
  await tester.ensureVisible(find.text('Đăng ký (+100 Xu)'));
  await tester.tap(find.text('Đăng ký (+100 Xu)'));
  await _pumpFrames(tester);
  expect(find.byType(RegisterPage), findsOneWidget);
}
