import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_text_field.dart';
import '../../../../profile/domain/password_change_form.dart';
import '../../../domain/password_strength.dart';
import '../../controllers/forgot_password_controller.dart';
import '../register_parts.dart';
import 'forgot_step_card.dart';

/// Bước 3: đặt mật khẩu mới. [onDone] chạy khi máy chủ đã đổi mật khẩu.
class ForgotNewPasswordStep extends ConsumerStatefulWidget {
  const ForgotNewPasswordStep({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  ConsumerState<ForgotNewPasswordStep> createState() =>
      _ForgotNewPasswordStepState();
}

class _ForgotNewPasswordStepState extends ConsumerState<ForgotNewPasswordStep> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _strength = ValueNotifier<int>(-1);
  bool _submitted = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    _strength.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(forgotPasswordControllerProvider.notifier)
        .resetPassword(_password.text);
    if (ok && mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(
      forgotPasswordControllerProvider.select((s) => s.isSubmitting),
    );
    final autovalidate = _submitted
        ? AutovalidateMode.onUserInteraction
        : AutovalidateMode.disabled;
    return Form(
      key: _formKey,
      child: ForgotStepCard(
        icon: Icons.lock_outline_rounded,
        title: 'Đặt Mật Khẩu Mới',
        description: 'Nên kết hợp chữ hoa, chữ thường và số để bảo mật tối đa.',
        children: [
          HeritageTextField(
            controller: _password,
            label: 'Mật khẩu mới',
            labelTrailing: ValueListenableBuilder<int>(
              valueListenable: _strength,
              builder: (_, score, _) => score < 0
                  ? const SizedBox.shrink()
                  : PasswordStrengthLabel(score: score),
            ),
            hint: 'Tối thiểu ${PasswordChangeForm.minLength} ký tự',
            icon: Icons.lock_outline_rounded,
            obscureText: true,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            autovalidateMode: autovalidate,
            onChanged: (value) => _strength.value = value.isEmpty
                ? -1
                : passwordStrengthScore(value),
            validator: (value) =>
                (value?.length ?? 0) < PasswordChangeForm.minLength
                ? 'Mật khẩu cần ít nhất ${PasswordChangeForm.minLength} ký tự'
                : null,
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
            autovalidateMode: autovalidate,
            onSubmitted: (_) => busy ? null : _submit(),
            validator: (value) =>
                PasswordChangeForm.confirm(value, next: _password.text),
          ),
          const ForgotStepError(),
          const SizedBox(height: 16),
          HeritageCapsButton(
            label: busy ? 'ĐANG LƯU...' : 'LƯU & ĐĂNG NHẬP LẠI',
            expand: true,
            fontSize: 11.5,
            letterSpacing: .92,
            onPressed: busy ? null : _submit,
          ),
        ],
      ),
    );
  }
}
