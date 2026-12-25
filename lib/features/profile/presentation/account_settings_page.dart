import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../core/widgets/heritage/heritage_snack.dart';
import '../domain/password_change_form.dart';
import 'controllers/account_settings_controller.dart';
import 'providers/profile_providers.dart';
import 'widgets/change_password_card.dart';
import 'widgets/delete_account_card.dart';
import 'widgets/delete_account_sheet.dart';
import 'widgets/security_lock_card.dart';
import 'widgets/sign_in_method_card.dart';

/// SH-07 Đổi Mật Khẩu & Bảo Mật: thẻ khóa sinh trắc (sắp có), form đổi mật
/// khẩu và vùng xóa tài khoản. Tài khoản Google/Apple không có mật khẩu nên
/// thay form bằng thẻ cho biết cách đăng nhập.
class AccountSettingsPage extends ConsumerWidget {
  const AccountSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentProfileProvider);
    final method = SignInMethod.from(user?.authProvider ?? 'credentials');
    // Tài khoản Google/Apple đã tự đặt mật khẩu vẫn đổi được như thường.
    final canChangePassword =
        user?.hasPassword == true || method == SignInMethod.password;
    return HeritageScaffold(
      title: 'Đổi Mật Khẩu & Bảo Mật',
      showPetals: false,
      onBack: () =>
          context.canPop() ? context.pop() : context.go(AppRoute.wallet),
      body: HeritageScrollBody(
        child: Column(
          children: [
            const SecurityLockCard(),
            const SizedBox(height: 16),
            if (canChangePassword)
              ChangePasswordCard(email: user?.email ?? '')
            else
              SignInMethodCard(method: method),
            const SizedBox(height: 16),
            DeleteAccountCard(onDelete: () => _confirmDelete(context, ref)),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDeleteAccountSheet(context);
    if (!confirmed || !context.mounted) return;
    final success = await ref
        .read(accountSettingsControllerProvider.notifier)
        .deleteAccount();
    if (!context.mounted) return;
    if (success) {
      context.go(AppRoute.login);
      return;
    }
    final message = ref
        .read(accountSettingsControllerProvider)
        .deleteAccountError;
    showHeritageSnack(
      context,
      message ?? 'Không thể xóa tài khoản. Vui lòng thử lại sau.',
    );
  }
}
