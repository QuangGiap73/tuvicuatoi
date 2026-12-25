enum ForgotPasswordStep { email, otp, newPassword }

class ForgotPasswordState {
  const ForgotPasswordState({
    this.step = ForgotPasswordStep.email,
    this.email = '',
    this.resetToken,
    this.expiresInMinutes,
    this.sendCount = 0,
    this.isSubmitting = false,
    this.errorMessage,
  });

  final ForgotPasswordStep step;
  final String email;
  final String? resetToken;
  final int? expiresInMinutes;

  /// Số lần mã đã được gửi. Màn OTP theo dõi số này để đếm ngược lại 60 giây
  /// mỗi khi có mã mới, không cần lưu thời gian trong state.
  final int sendCount;
  final bool isSubmitting;
  final String? errorMessage;

  ForgotPasswordState copyWith({
    ForgotPasswordStep? step,
    String? email,
    String? resetToken,
    int? expiresInMinutes,
    int? sendCount,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    bool clearToken = false,
  }) => ForgotPasswordState(
    step: step ?? this.step,
    email: email ?? this.email,
    resetToken: clearToken ? null : resetToken ?? this.resetToken,
    expiresInMinutes: expiresInMinutes ?? this.expiresInMinutes,
    sendCount: sendCount ?? this.sendCount,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
