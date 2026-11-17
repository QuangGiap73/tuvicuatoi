import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:tuvicuatoi/features/auth/data/auth_repository.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late AuthRepository repository;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
    adapter = DioAdapter(dio: dio, matcher: const FullHttpRequestMatcher());
    repository = AuthRepository(dio);
  });

  test('login posts credentials and parses session', () async {
    adapter.onPost(
      '/auth/login/',
      (server) => server.reply(200, {
        'success': true,
        'token': 'login-token',
        'user': {
          'id': 'user-1',
          'email': 'member@example.com',
          'fullName': 'Nguyễn Văn An',
          'coinBalance': 300,
          'isPremium': false,
          'role': 'member',
          'authProvider': 'credentials',
          'createdAt': '2026-09-14T14:54:00Z',
        },
      }),
      data: {'email': 'member@example.com', 'password': 'MatKhau@123'},
    );

    final session = await repository.login(
      email: ' member@example.com ',
      password: 'MatKhau@123',
    );

    expect(session.token, 'login-token');
    expect(session.user.fullName, 'Nguyễn Văn An');
    expect(session.user.coinBalance, 300);
    expect(session.user.memberSince, '2026-09-14T14:54:00Z');
  });

  test(
    'register posts only supplied optional fields and parses session',
    () async {
      adapter.onPost(
        '/auth/register/',
        (server) => server.reply(200, {
          'success': true,
          'session_id': 'register-token',
          'user': {
            'id': 'user-2',
            'email': 'new@example.com',
            'fullName': 'Nguyễn Văn Bình',
            'coinBalance': 300,
            'isPremium': false,
            'role': 'member',
            'authProvider': 'credentials',
          },
        }),
        data: {
          'email': 'new@example.com',
          'password': 'MatKhau@123',
          'fullName': 'Nguyễn Văn Bình',
        },
      );

      final session = await repository.register(
        email: 'new@example.com',
        password: 'MatKhau@123',
        fullName: 'Nguyễn Văn Bình',
      );

      expect(session.token, 'register-token');
      expect(session.user.email, 'new@example.com');
    },
  );

  test('login exposes the backend error message', () async {
    adapter.onPost(
      '/auth/login/',
      (server) => server.reply(400, {
        'success': false,
        'message': 'Thông tin đăng nhập không chính xác',
      }),
      data: {'email': 'wrong@example.com', 'password': 'wrong-pass'},
    );

    expect(
      () =>
          repository.login(email: 'wrong@example.com', password: 'wrong-pass'),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          'Thông tin đăng nhập không chính xác',
        ),
      ),
    );
  });

  test('Google login sends the ID token as credential', () async {
    adapter.onPost(
      '/auth/google/',
      (server) => server.reply(200, {
        'success': true,
        'token': 'backend-token',
        'user': {
          'id': 'google-user',
          'email': 'google@example.com',
          'fullName': 'Google User',
          'coinBalance': 300,
          'isPremium': false,
          'role': 'member',
          'authProvider': 'google',
        },
      }),
      data: {'credential': 'google-id-token'},
    );

    final session = await repository.loginWithGoogle('google-id-token');

    expect(session.token, 'backend-token');
    expect(session.user.authProvider, 'google');
  });

  test('Apple login supports repeat sign-in without name fields', () async {
    adapter.onPost(
      '/auth/apple/',
      (server) => server.reply(200, {
        'success': true,
        'token': 'apple-session',
        'user': {'id': 'apple-user', 'authProvider': 'apple'},
      }),
      data: {
        'identityToken': 'apple-id-token',
        'authorizationCode': 'one-use-code',
      },
    );
    final session = await repository.loginWithApple(
      identityToken: 'apple-id-token',
      authorizationCode: 'one-use-code',
    );
    expect(session.token, 'apple-session');
    expect(session.user.authProvider, 'apple');
  });

  test(
    'Apple login forwards first authorization name and backend errors',
    () async {
      adapter.onPost(
        '/auth/apple/',
        (server) => server.reply(401, {'message': 'Token Apple không hợp lệ.'}),
        data: {
          'identityToken': 'invalid-token',
          'authorizationCode': 'code',
          'givenName': 'An',
          'familyName': 'Nguyễn',
        },
      );
      expect(
        () => repository.loginWithApple(
          identityToken: 'invalid-token',
          authorizationCode: 'code',
          givenName: 'An',
          familyName: 'Nguyễn',
        ),
        throwsA(
          isA<AuthException>().having(
            (error) => error.message,
            'message',
            'Token Apple không hợp lệ.',
          ),
        ),
      );
    },
  );

  test('delete account uses the authenticated delete endpoint', () async {
    adapter.onDelete(
      '/auth/delete-account/',
      (server) => server.reply(200, {
        'success': true,
        'message': 'Tài khoản đã được xóa.',
      }),
    );

    await repository.deleteAccount();
  });

  test('delete account exposes the backend error message', () async {
    adapter.onDelete(
      '/auth/delete-account/',
      (server) => server.reply(400, {
        'success': false,
        'message': 'Không thể xác minh yêu cầu xóa tài khoản.',
      }),
    );

    expect(
      repository.deleteAccount,
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          'Không thể xác minh yêu cầu xóa tài khoản.',
        ),
      ),
    );
  });

  test('user parses Django date_joined as memberSince', () async {
    adapter.onPost(
      '/auth/login/',
      (server) => server.reply(200, {
        'success': true,
        'token': 'member-token',
        'user': {
          'id': 'member-user',
          'email': 'member@example.com',
          'fullName': 'Member',
          'coinBalance': 0,
          'isPremium': false,
          'role': 'member',
          'authProvider': 'credentials',
          'date_joined': '2026-09-14T14:54:00Z',
        },
      }),
      data: {'email': 'member@example.com', 'password': 'password'},
    );

    final session = await repository.login(
      email: 'member@example.com',
      password: 'password',
    );

    expect(session.user.memberSince, '2026-09-14T14:54:00Z');
  });

  test('me parses the extended account benefits and profile fields', () async {
    adapter.onGet(
      '/auth/me/',
      (server) => server.reply(200, {
        'success': true,
        'authenticated': true,
        'user': {
          'id': 'premium-user',
          'email': 'premium@example.com',
          'fullName': 'Nguyễn Văn A',
          'displayName': 'Văn A',
          'solarTime': '06:30',
          'coinBalance': 1500,
          'unlimitedCoins': true,
          'isPremium': true,
          'role': 'premium',
          'authProvider': 'credentials',
          'hasPassword': true,
          'packageBadge': 'PREMIUM',
          'premiumExpiryDate': '2026-11-19T00:00:00.000Z',
          'aiDailyLimit': 999999,
          'hasUnlimitedSavedCharts': true,
          'hasDeepInterpretation': true,
          'hasPdfExport': true,
          'hasPriorityServer': true,
        },
      }),
    );

    final user = await repository.me();

    expect(user.displayName, 'Văn A');
    expect(user.birthTime, '06:30');
    expect(user.hasPassword, isTrue);
    expect(user.unlimitedCoins, isTrue);
    expect(user.packageBadge, 'PREMIUM');
    expect(user.aiDailyLimit, 999999);
    expect(user.hasUnlimitedSavedCharts, isTrue);
    expect(user.hasDeepInterpretation, isTrue);
    expect(user.hasPdfExport, isTrue);
    expect(user.hasPriorityServer, isTrue);
  });

  test('forgot password completes the documented OTP flow', () async {
    adapter.onPost(
      '/auth/forgot-password/',
      (server) => server.reply(200, {
        'success': true,
        'expiresInMinutes': 15,
        'emailSent': true,
      }),
      data: {'email': 'member@example.com'},
    );
    adapter.onPost(
      '/auth/verify-reset-code/',
      (server) => server.reply(200, {
        'success': true,
        'valid': true,
        'recoveryToken': 'recovery-token',
      }),
      data: {'email': 'member@example.com', 'code': '839201'},
    );
    adapter.onPost(
      '/auth/reset-password/',
      (server) => server.reply(200, {'success': true}),
      data: {
        'email': 'member@example.com',
        'reset_token': 'recovery-token',
        'new_password': 'MatKhauMoi@2026',
      },
    );

    final expires = await repository.requestPasswordReset(
      ' member@example.com ',
    );
    final token = await repository.verifyPasswordResetCode(
      email: 'member@example.com',
      code: '839201',
    );
    await repository.resetPassword(
      email: 'member@example.com',
      resetToken: token,
      newPassword: 'MatKhauMoi@2026',
    );

    expect(expires, 15);
    expect(token, 'recovery-token');
  });
}
