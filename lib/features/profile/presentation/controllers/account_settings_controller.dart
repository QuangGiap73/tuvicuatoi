import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/data/auth_repository.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../ai_chat/data/ai_chat_history_store.dart';
import '../../data/profile_repository.dart';
import '../state/account_settings_state.dart';

class AccountSettingsController extends Notifier<AccountSettingsState> {
  @override
  AccountSettingsState build() => const AccountSettingsState();

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (state.isChangingPassword) return false;
    state = state.copyWith(isChangingPassword: true, clearPasswordError: true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .changePassword(
            currentPassword: currentPassword,
            newPassword: newPassword,
          );
      state = state.copyWith(
        isChangingPassword: false,
        clearPasswordError: true,
      );
      return true;
    } on PasswordChangeException catch (error) {
      state = state.copyWith(
        isChangingPassword: false,
        passwordError: error.message,
        passwordErrorField: error.field,
      );
      return false;
    } on AuthException catch (error) {
      state = state.copyWith(
        isChangingPassword: false,
        passwordError: error.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isChangingPassword: false,
        passwordError: 'Không thể đổi mật khẩu. Vui lòng thử lại.',
      );
      return false;
    }
  }

  void clearPasswordError() => state = state.copyWith(clearPasswordError: true);

  Future<bool> deleteAccount() async {
    if (state.isDeletingAccount) return false;
    final user = ref.read(authControllerProvider).asData?.value?.user;
    if (user == null) {
      state = state.copyWith(
        deleteAccountError: 'Phiên đăng nhập không hợp lệ.',
      );
      return false;
    }

    state = state.copyWith(
      isDeletingAccount: true,
      clearDeleteAccountError: true,
    );
    try {
      await ref.read(authControllerProvider.notifier).deleteAccount();
      final localUserId = user.id.isNotEmpty ? user.id : user.email;
      await ref
          .read(aiChatHistoryStoreProvider)
          .deleteUser(userId: localUserId);
      state = state.copyWith(
        isDeletingAccount: false,
        clearDeleteAccountError: true,
      );
      return true;
    } on AuthException catch (error) {
      state = state.copyWith(
        isDeletingAccount: false,
        deleteAccountError: error.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isDeletingAccount: false,
        deleteAccountError: 'Không thể xóa tài khoản. Vui lòng thử lại sau.',
      );
      return false;
    }
  }
}

final accountSettingsControllerProvider =
    NotifierProvider<AccountSettingsController, AccountSettingsState>(
      AccountSettingsController.new,
    );
