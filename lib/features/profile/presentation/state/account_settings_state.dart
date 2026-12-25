class AccountSettingsState {
  const AccountSettingsState({
    this.isChangingPassword = false,
    this.passwordError,
    this.passwordErrorField,
    this.isDeletingAccount = false,
    this.deleteAccountError,
  });

  final bool isChangingPassword;
  final String? passwordError;

  /// Ô nhập máy chủ báo sai (`currentPassword`...); `null` là lỗi chung.
  final String? passwordErrorField;
  final bool isDeletingAccount;
  final String? deleteAccountError;

  AccountSettingsState copyWith({
    bool? isChangingPassword,
    String? passwordError,
    String? passwordErrorField,
    bool clearPasswordError = false,
    bool? isDeletingAccount,
    String? deleteAccountError,
    bool clearDeleteAccountError = false,
  }) => AccountSettingsState(
    isChangingPassword: isChangingPassword ?? this.isChangingPassword,
    passwordError: clearPasswordError
        ? null
        : passwordError ?? this.passwordError,
    passwordErrorField: clearPasswordError
        ? null
        : passwordErrorField ?? this.passwordErrorField,
    isDeletingAccount: isDeletingAccount ?? this.isDeletingAccount,
    deleteAccountError: clearDeleteAccountError
        ? null
        : deleteAccountError ?? this.deleteAccountError,
  );
}
