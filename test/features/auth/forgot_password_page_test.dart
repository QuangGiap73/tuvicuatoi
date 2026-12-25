import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/data/auth_repository.dart';
import 'package:tuvicuatoi/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:tuvicuatoi/features/auth/presentation/widgets/forgot/forgot_otp_step.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository() : super(Dio());

  final sent = <String>[];
  final verified = <({String email, String code})>[];
  final resets = <({String email, String token, String password})>[];
  String? sendError;
  String? verifyError;
  String? resetError;

  @override
  Future<int?> requestPasswordReset(String email) async {
    sent.add(email.trim());
    if (sendError != null) throw AuthException(sendError!);
    return 15;
  }

  @override
  Future<String> verifyPasswordResetCode({
    required String email,
    required String code,
  }) async {
    verified.add((email: email, code: code));
    if (verifyError != null) throw AuthException(verifyError!);
    return 'rec_token';
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String resetToken,
    required String newPassword,
  }) async {
    resets.add((email: email, token: resetToken, password: newPassword));
    if (resetError != null) throw AuthException(resetError!);
  }
}

late _FakeAuthRepository _repo;

Future<void> _pump(WidgetTester tester, {String initialEmail = ''}) async {
  tester.view.physicalSize = const Size(390 * 2, 1000 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _repo = _FakeAuthRepository();
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(
        path: '/start',
        builder: (context, _) => Scaffold(
          body: TextButton(
            onPressed: () => context.push('/forgot'),
            child: const Text('mở'),
          ),
        ),
      ),
      GoRoute(
        path: '/forgot',
        builder: (_, _) => ForgotPasswordPage(initialEmail: initialEmail),
      ),
      GoRoute(
        path: AppRoute.login,
        builder: (_, _) => const Scaffold(body: Text('màn đăng nhập')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(_repo)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.tap(find.text('mở'));
  await tester.pumpAndSettle();
}

Future<void> _enterEmail(WidgetTester tester, String email) async {
  await tester.enterText(find.byType(TextField), email);
  await tester.tap(find.text('GỬI MÃ OTP 6 SỐ'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _enterOtp(WidgetTester tester, String code) async {
  await tester.enterText(find.byType(TextField), code);
  await tester.pump();
}

Future<void> _toOtpStep(WidgetTester tester) async {
  await _enterEmail(tester, 'tung@tuvicuatoi.com');
}

void main() {
  testWidgets('bước 1: email gợi ý sẵn, kiểm tra định dạng trước khi gửi', (
    tester,
  ) async {
    await _pump(tester, initialEmail: 'goi.y@example.com');
    expect(find.text('Quên Mật Khẩu'), findsOneWidget);
    expect(find.text('Nhập Email Đã Đăng Ký'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'goi.y@example.com',
    );

    await _enterEmail(tester, 'khong-hop-le');
    expect(find.text('Email chưa hợp lệ'), findsOneWidget);
    expect(_repo.sent, isEmpty);

    await _enterEmail(tester, '');
    expect(find.text('Vui lòng nhập email'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('gửi mã thành công: sang bước OTP, hiện email và đếm ngược', (
    tester,
  ) async {
    await _pump(tester);
    await _toOtpStep(tester);

    expect(_repo.sent, ['tung@tuvicuatoi.com']);
    expect(find.text('Nhập Mã OTP 6 Chữ Số'), findsOneWidget);
    expect(
      find.textContaining('tung@tuvicuatoi.com', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('Gửi lại mã xác thực sau', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('60s', findRichText: true), findsOneWidget);
    expect(find.textContaining('15 phút'), findsOneWidget);

    await tester.pump(const Duration(seconds: 12));
    expect(find.textContaining('48s', findRichText: true), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('máy chủ từ chối email: báo lỗi và ở lại bước 1', (tester) async {
    await _pump(tester);
    _repo.sendError = 'Không tìm thấy tài khoản với địa chỉ email này';
    await _enterEmail(tester, 'la@example.com');

    expect(
      find.text('Không tìm thấy tài khoản với địa chỉ email này'),
      findsOneWidget,
    );
    expect(find.text('Nhập Email Đã Đăng Ký'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('OTP chưa đủ 6 số thì không gọi máy chủ', (tester) async {
    await _pump(tester);
    await _toOtpStep(tester);
    await _enterOtp(tester, '123');
    await tester.tap(find.text('XÁC THỰC MÃ OTP'));
    await tester.pump();

    expect(find.text('Vui lòng nhập đủ mã OTP 6 số.'), findsOneWidget);
    expect(_repo.verified, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('ô OTP chỉ nhận chữ số, tối đa 6', (tester) async {
    await _pump(tester);
    await _toOtpStep(tester);
    await _enterOtp(tester, '12ab3456789');

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '123456',
    );
    // Sáu chữ số hiện trên sáu ô.
    for (final d in '123456'.split('')) {
      expect(find.text(d), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('OTP sai: báo lỗi, ở lại bước 2', (tester) async {
    await _pump(tester);
    await _toOtpStep(tester);
    _repo.verifyError = 'Mã xác thực không chính xác hoặc đã hết hạn.';
    await _enterOtp(tester, '111111');
    await tester.tap(find.text('XÁC THỰC MÃ OTP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.text('Mã xác thực không chính xác hoặc đã hết hạn.'),
      findsOneWidget,
    );
    expect(find.text('Nhập Mã OTP 6 Chữ Số'), findsOneWidget);
    expect(_repo.verified.single.code, '111111');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hết 60 giây mới gửi lại được, gửi lại thì đếm lại', (
    tester,
  ) async {
    await _pump(tester);
    await _toOtpStep(tester);
    await _enterOtp(tester, '123');
    await tester.pump(const Duration(seconds: forgotResendSeconds));

    expect(find.text('Gửi lại mã xác thực'), findsOneWidget);
    await tester.tap(find.text('Gửi lại mã xác thực'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(_repo.sent.length, 2);
    expect(find.text('Đã gửi lại mã xác thực.'), findsOneWidget);
    expect(find.textContaining('60s', findRichText: true), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
      reason: 'mã cũ không còn dùng được nên xóa ô nhập',
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('quay lại bước 1 bằng nhãn "1. Email", giữ email đã nhập', (
    tester,
  ) async {
    await _pump(tester);
    await _toOtpStep(tester);
    await tester.tap(find.text('1. Email'));
    await tester.pump();

    expect(find.text('Nhập Email Đã Đăng Ký'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'tung@tuvicuatoi.com',
    );
    // Không nhảy tới bước sau bằng cách chạm nhãn.
    await tester.tap(find.text('3. MK Mới'));
    await tester.pump();
    expect(find.text('Nhập Email Đã Đăng Ký'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('đủ 3 bước: đặt mật khẩu mới rồi về màn đăng nhập', (
    tester,
  ) async {
    await _pump(tester);
    await _toOtpStep(tester);
    await _enterOtp(tester, '482916');
    await tester.tap(find.text('XÁC THỰC MÃ OTP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(_repo.verified.single, (
      email: 'tung@tuvicuatoi.com',
      code: '482916',
    ));
    expect(find.text('Đặt Mật Khẩu Mới'), findsOneWidget);

    // Mật khẩu xác nhận lệch bị chặn.
    await tester.enterText(find.byType(TextField).at(0), 'MatKhauMoi@2026');
    await tester.enterText(find.byType(TextField).at(1), 'khac');
    await tester.tap(find.text('LƯU & ĐĂNG NHẬP LẠI'));
    await tester.pump();
    expect(find.text('Mật khẩu xác nhận chưa khớp'), findsOneWidget);
    expect(_repo.resets, isEmpty);

    await tester.enterText(find.byType(TextField).at(1), 'MatKhauMoi@2026');
    await tester.tap(find.text('LƯU & ĐĂNG NHẬP LẠI'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(_repo.resets.single, (
      email: 'tung@tuvicuatoi.com',
      token: 'rec_token',
      password: 'MatKhauMoi@2026',
    ));
    expect(
      find.text('màn đăng nhập'),
      findsNothing,
      reason: 'trang được mở bằng push nên quay lại màn trước đó',
    );
    expect(find.text('mở'), findsOneWidget);
    expect(
      find.text('Đặt lại mật khẩu thành công. Bạn có thể đăng nhập ngay.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('token hết hạn khi đặt mật khẩu: báo lỗi, giữ chữ đã nhập', (
    tester,
  ) async {
    await _pump(tester);
    await _toOtpStep(tester);
    await _enterOtp(tester, '482916');
    await tester.tap(find.text('XÁC THỰC MÃ OTP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    _repo.resetError = 'Mã khôi phục không hợp lệ hoặc đã hết hạn.';
    await tester.enterText(find.byType(TextField).at(0), 'MatKhauMoi@2026');
    await tester.enterText(find.byType(TextField).at(1), 'MatKhauMoi@2026');
    await tester.tap(find.text('LƯU & ĐĂNG NHẬP LẠI'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.text('Mã khôi phục không hợp lệ hoặc đã hết hạn.'),
      findsOneWidget,
    );
    expect(find.text('Đặt Mật Khẩu Mới'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
