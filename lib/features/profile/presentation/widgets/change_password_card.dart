import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_background.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../../../core/widgets/heritage/heritage_text_field.dart';
import '../../../auth/domain/password_strength.dart';
import '../../../auth/presentation/widgets/heritage_auth_widgets.dart';
import '../../../auth/presentation/widgets/register_parts.dart';
import '../../domain/password_change_form.dart';
import '../controllers/account_settings_controller.dart';

/// Thẻ "ĐỔI MẬT KHẨU TÀI KHOẢN" của SH-07: ba ô nhập và nút cập nhật.
///
/// Lỗi "mật khẩu hiện tại sai" của máy chủ hiện ngay dưới ô đó và tự mất khi
/// người dùng sửa lại mật khẩu; các lỗi khác hiện thành dải đỏ phía trên nút.
class ChangePasswordCard extends ConsumerStatefulWidget {
  const ChangePasswordCard({required this.email, super.key});

  /// Email gợi ý sẵn cho "Quên mật khẩu hiện tại?".
  final String email;

  @override
  ConsumerState<ChangePasswordCard> createState() => _ChangePasswordCardState();
}

class _ChangePasswordCardState extends ConsumerState<ChangePasswordCard> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  final _strength = ValueNotifier<int>(-1);

  /// Sau lần bấm nút đầu tiên, các ô báo lỗi ngay khi người dùng sửa.
  bool _submitted = false;

  /// Mật khẩu hiện tại mà máy chủ vừa từ chối, kèm câu báo lỗi của máy chủ.
  String? _rejectedCurrent;
  String? _rejectedMessage;

  AutovalidateMode get _autovalidate => _submitted
      ? AutovalidateMode.onUserInteraction
      : AutovalidateMode.disabled;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    _strength.dispose();
    super.dispose();
  }

  String? _validateCurrent(String? value) {
    if (_rejectedCurrent != null && value == _rejectedCurrent) {
      return _rejectedMessage;
    }
    return PasswordChangeForm.current(value);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(accountSettingsControllerProvider.notifier);
    final currentPassword = _current.text;
    final ok = await controller.changePassword(
      currentPassword: currentPassword,
      newPassword: _new.text,
    );
    if (!mounted) return;
    if (ok) {
      _current.clear();
      _new.clear();
      _confirm.clear();
      _strength.value = -1;
      _formKey.currentState?.reset();
      setState(() {
        _submitted = false;
        _rejectedCurrent = null;
      });
      showHeritageSnack(context, 'Đổi mật khẩu thành công.');
      return;
    }
    final state = ref.read(accountSettingsControllerProvider);
    if (state.passwordErrorField == 'currentPassword') {
      _rejectedCurrent = currentPassword;
      _rejectedMessage = state.passwordError;
      controller.clearPasswordError();
      _formKey.currentState?.validate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(
      accountSettingsControllerProvider.select((s) => s.isChangingPassword),
    );
    final error = ref.watch(
      accountSettingsControllerProvider.select((s) => s.passwordError),
    );
    return HeritageFrame(
      fillWidth: true,
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HeritageSectionTitle('ĐỔI MẬT KHẨU TÀI KHOẢN'),
            const SizedBox(height: 12),
            HeritageTextField(
              controller: _current,
              label: 'Mật khẩu hiện tại',
              labelTrailing: _ForgotLink(email: widget.email),
              hint: 'Nhập mật khẩu hiện tại...',
              icon: Icons.lock_outline_rounded,
              obscureText: true,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.password],
              autovalidateMode: _autovalidate,
              validator: _validateCurrent,
            ),
            const SizedBox(height: 12),
            HeritageTextField(
              controller: _new,
              label:
                  'Mật khẩu mới (tối thiểu ${PasswordChangeForm.minLength} ký tự)',
              labelTrailing: ValueListenableBuilder<int>(
                valueListenable: _strength,
                builder: (_, score, _) => score < 0
                    ? const SizedBox.shrink()
                    : PasswordStrengthLabel(score: score),
              ),
              hint: 'Gồm chữ hoa, số và ký tự đặc biệt',
              icon: Icons.lock_outline_rounded,
              obscureText: true,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              autovalidateMode: _autovalidate,
              onChanged: (value) => _strength.value = value.isEmpty
                  ? -1
                  : passwordStrengthScore(value),
              validator: (value) =>
                  PasswordChangeForm.next(value, current: _current.text),
            ),
            ValueListenableBuilder<int>(
              valueListenable: _strength,
              builder: (_, score, _) => score < 0
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: PasswordStrengthBar(score: score),
                    ),
            ),
            const SizedBox(height: 12),
            HeritageTextField(
              controller: _confirm,
              label: 'Xác nhận mật khẩu mới',
              hint: 'Nhập lại mật khẩu mới...',
              icon: Icons.check_rounded,
              obscureText: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              autovalidateMode: _autovalidate,
              onSubmitted: (_) => busy ? null : _submit(),
              validator: (value) =>
                  PasswordChangeForm.confirm(value, next: _new.text),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              AuthErrorBanner(error),
            ],
            const SizedBox(height: 16),
            HeritageCapsButton(
              label: busy ? 'ĐANG CẬP NHẬT...' : 'CẬP NHẬT MẬT KHẨU',
              expand: true,
              fontSize: 11.5,
              letterSpacing: .92,
              leading: Icons.shield_outlined,
              onPressed: busy ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _ForgotLink extends StatelessWidget {
  const _ForgotLink({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Quên mật khẩu hiện tại',
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push(
        '${AppRoute.forgotPassword}?email=${Uri.encodeQueryComponent(email)}',
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 8, bottom: 2),
        child: Text(
          'Quên mật khẩu?',
          style: HeritageText.sans(
            size: 10.5,
            weight: 700,
            color: HeritageColors.crimson,
          ),
        ),
      ),
    ),
  );
}
