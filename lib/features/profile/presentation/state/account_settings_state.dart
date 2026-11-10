class AccountSettingsState {
  const AccountSettingsState({
    this.isChangingPassword = false,
    this.passwordError,
    this.isDeletingAccount = false,
    this.deleteAccountError,
  });

  final bool isChangingPassword;
  final String? passwordError;
  final bool isDeletingAccount;
  final String? deleteAccountError;

  AccountSettingsState copyWith({
    bool? isChangingPassword,
    String? passwordError,
    bool clearPasswordError = false,
    bool? isDeletingAccount,
    String? deleteAccountError,
    bool clearDeleteAccountError = false,
  }) => AccountSettingsState(
    isChangingPassword: isChangingPassword ?? this.isChangingPassword,
    passwordError: clearPasswordError
        ? null
        : passwordError ?? this.passwordError,
    isDeletingAccount: isDeletingAccount ?? this.isDeletingAccount,
    deleteAccountError: clearDeleteAccountError
        ? null
        : deleteAccountError ?? this.deleteAccountError,
  );
}
