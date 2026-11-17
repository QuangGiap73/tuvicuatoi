import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'auth_repository.dart';

class AppleAuthService {
  Future<AuthorizationCredentialAppleID?> authenticate() async {
    if (kIsWeb ||
        defaultTargetPlatform != TargetPlatform.iOS ||
        !await SignInWithApple.isAvailable()) {
      throw const AuthException(
        'Đăng nhập Apple chỉ khả dụng trên iOS được hỗ trợ.',
      );
    }
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      if (credential.identityToken == null ||
          credential.identityToken!.isEmpty ||
          credential.authorizationCode.isEmpty) {
        throw const AuthException(
          'Apple không trả về thông tin xác thực hợp lệ.',
        );
      }
      return credential;
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) return null;
      throw const AuthException('Không thể đăng nhập Apple. Vui lòng thử lại.');
    } on SignInWithAppleException {
      throw const AuthException(
        'Không thể kết nối đăng nhập Apple trên thiết bị này.',
      );
    }
  }
}

final appleAuthServiceProvider = Provider<AppleAuthService>(
  (ref) => AppleAuthService(),
);
