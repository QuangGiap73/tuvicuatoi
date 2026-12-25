import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_text_field.dart';
import '../../controllers/forgot_password_controller.dart';
import 'forgot_step_card.dart';

/// Bước 1: nhập email để nhận mã OTP.
class ForgotEmailStep extends ConsumerStatefulWidget {
  const ForgotEmailStep({required this.initialEmail, super.key});

  final String initialEmail;

  @override
  ConsumerState<ForgotEmailStep> createState() => _ForgotEmailStepState();
}

class _ForgotEmailStepState extends ConsumerState<ForgotEmailStep> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  static String? validate(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Vui lòng nhập email';
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
        ? null
        : 'Email chưa hợp lệ';
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(forgotPasswordControllerProvider.notifier)
        .sendCode(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(
      forgotPasswordControllerProvider.select((s) => s.isSubmitting),
    );
    return Form(
      key: _formKey,
      child: ForgotStepCard(
        icon: Icons.mail_outline_rounded,
        title: 'Nhập Email Đã Đăng Ký',
        description:
            'Hệ thống sẽ gửi mã xác thực OTP gồm 6 chữ số về hộp thư của bạn '
            'trong giây lát.',
        children: [
          HeritageTextField(
            controller: _email,
            label: 'Email tài khoản',
            hint: 'tenban@gmail.com',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            onSubmitted: (_) => busy ? null : _submit(),
            validator: validate,
          ),
          const ForgotStepError(),
          const SizedBox(height: 16),
          HeritageCapsButton(
            label: busy ? 'ĐANG GỬI MÃ...' : 'GỬI MÃ OTP 6 SỐ',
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
