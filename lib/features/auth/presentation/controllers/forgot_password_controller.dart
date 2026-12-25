import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth_repository.dart';
import '../state/forgot_password_state.dart';

class ForgotPasswordController extends Notifier<ForgotPasswordState> {
  @override
  ForgotPasswordState build() => const ForgotPasswordState();

  Future<bool> sendCode(String email) async {
    if (state.isSubmitting) return false;
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final expires = await ref
          .read(authRepositoryProvider)
          .requestPasswordReset(email);
      state = state.copyWith(
        step: ForgotPasswordStep.otp,
        email: email.trim(),
        expiresInMinutes: expires,
        sendCount: state.sendCount + 1,
        isSubmitting: false,
        clearError: true,
      );
      return true;
    } on AuthException catch (error) {
      state = state.copyWith(isSubmitting: false, errorMessage: error.message);
      return false;
    }
  }

  Future<bool> verifyCode(String code) async {
    if (state.isSubmitting) return false;
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final token = await ref
          .read(authRepositoryProvider)
          .verifyPasswordResetCode(email: state.email, code: code);
      state = state.copyWith(
        step: ForgotPasswordStep.newPassword,
        resetToken: token,
        isSubmitting: false,
        clearError: true,
      );
      return true;
    } on AuthException catch (error) {
      state = state.copyWith(isSubmitting: false, errorMessage: error.message);
      return false;
    }
  }

  Future<bool> resetPassword(String newPassword) async {
    final token = state.resetToken;
    if (state.isSubmitting || token == null) return false;
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      await ref
          .read(authRepositoryProvider)
          .resetPassword(
            email: state.email,
            resetToken: token,
            newPassword: newPassword,
          );
      state = state.copyWith(isSubmitting: false, clearError: true);
      return true;
    } on AuthException catch (error) {
      state = state.copyWith(isSubmitting: false, errorMessage: error.message);
      return false;
    }
  }

  /// Quay về một bước trước đó (chạm vào nhãn bước phía trên). Không cho nhảy
  /// tới bước sau vì chưa có mã/token hợp lệ.
  void backTo(ForgotPasswordStep target) {
    if (state.isSubmitting || target.index >= state.step.index) return;
    state = state.copyWith(step: target, clearError: true, clearToken: true);
  }
}

final forgotPasswordControllerProvider =
    NotifierProvider.autoDispose<ForgotPasswordController, ForgotPasswordState>(
      ForgotPasswordController.new,
    );
