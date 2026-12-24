import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_provider.dart';
import '../domain/auth_user.dart';

class AuthException implements Exception {
  const AuthException(this.message, {this.unauthorized = false});
  final String message;

  /// Máy chủ từ chối phiên (401/403 hoặc phản hồi báo phiên không hợp lệ).
  /// Khác với lỗi mạng/máy chủ tạm thời: chỉ khi này mới được xoá token.
  final bool unauthorized;
  @override
  String toString() => message;
}

class AuthRepository {
  const AuthRepository(this._dio);
  final Dio _dio;

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/login/',
        data: {'email': email.trim(), 'password': password},
      );
      return _sessionFrom(response.data);
    } on DioException catch (error) {
      throw AuthException(_messageFrom(error));
    }
  }

  Future<AuthSession> register({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String? referralCode,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/register/',
        data: {
          'email': email.trim(),
          'password': password,
          'fullName': fullName.trim(),
          if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
          if (referralCode != null && referralCode.trim().isNotEmpty)
            'referralCode': referralCode.trim(),
        },
      );
      return _sessionFrom(response.data);
    } on DioException catch (error) {
      throw AuthException(_messageFrom(error));
    }
  }

  Future<AuthSession> loginWithGoogle(String credential) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/google/',
        data: {'credential': credential},
      );
      return _sessionFrom(response.data);
    } on DioException catch (error) {
      throw AuthException(_messageFrom(error));
    }
  }

  Future<AuthSession> loginWithApple({
    required String identityToken,
    required String authorizationCode,
    String? givenName,
    String? familyName,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/apple/',
        data: {
          'identityToken': identityToken,
          'authorizationCode': authorizationCode,
          'givenName': ?givenName,
          'familyName': ?familyName,
        },
      );
      return _sessionFrom(response.data);
    } on DioException catch (error) {
      throw AuthException(_messageFrom(error));
    }
  }

  Future<AuthUser> me() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/auth/me/');
      final data = response.data;
      final user = data?['user'];
      if (data?['success'] != true || user is! Map) {
        throw const AuthException(
          'Phiên đăng nhập không hợp lệ.',
          unauthorized: true,
        );
      }
      return AuthUser.fromJson(Map<String, dynamic>.from(user));
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw AuthException(
        _messageFrom(error),
        unauthorized: status == 401 || status == 403,
      );
    }
  }

  Future<int?> requestPasswordReset(String email) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/forgot-password/',
        data: {'email': email.trim()},
      );
      final data = response.data;
      if (data?['success'] != true) {
        throw const AuthException('Không thể gửi mã xác thực.');
      }
      return (data?['expiresInMinutes'] as num?)?.toInt();
    } on DioException catch (error) {
      throw AuthException(_messageFrom(error));
    }
  }

  Future<String> verifyPasswordResetCode({
    required String email,
    required String code,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/verify-reset-code/',
        data: {'email': email.trim(), 'code': code.trim()},
      );
      final data = response.data;
      final token = data?['recoveryToken'] ?? data?['reset_token'];
      if (data?['success'] != true ||
          data?['valid'] != true ||
          token == null ||
          token.toString().isEmpty) {
        throw const AuthException('Mã xác thực không hợp lệ hoặc đã hết hạn.');
      }
      return token.toString();
    } on DioException catch (error) {
      throw AuthException(_messageFrom(error));
    }
  }

  Future<void> resetPassword({
    required String email,
    required String resetToken,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/reset-password/',
        data: {
          'email': email.trim(),
          'reset_token': resetToken,
          'new_password': newPassword,
        },
      );
      if (response.data?['success'] != true) {
        throw const AuthException('Không thể đặt lại mật khẩu.');
      }
    } on DioException catch (error) {
      throw AuthException(_messageFrom(error));
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post<void>('/auth/logout/');
    } on DioException catch (error) {
      if (error.response?.statusCode != 401) rethrow;
    }
  }

  Future<void> deleteAccount() async {
    try {
      final response = await _dio.delete<Object?>('/auth/delete-account/');
      final body = response.data;
      if (body is Map && body['success'] == false) {
        final message = body['message'] ?? body['error'] ?? body['detail'];
        throw AuthException(message?.toString() ?? 'Không thể xóa tài khoản.');
      }
    } on DioException catch (error) {
      throw AuthException(_messageFrom(error));
    }
  }

  AuthSession _sessionFrom(Map<String, dynamic>? data) {
    final token = (data?['token'] ?? data?['session_id'])?.toString();
    final user = data?['user'];
    if (data?['success'] != true ||
        token == null ||
        token.isEmpty ||
        user is! Map) {
      throw const AuthException('Phản hồi đăng nhập không hợp lệ.');
    }
    return AuthSession(
      token: token,
      user: AuthUser.fromJson(Map<String, dynamic>.from(user)),
    );
  }

  String _messageFrom(DioException error) {
    final data = error.response?.data;
    if (data is Map) {
      final message = data['message'] ?? data['error'] ?? data['detail'];
      if (message is String && message.trim().isNotEmpty) return message;
    }
    return error.userMessage;
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(dioProvider)),
);
