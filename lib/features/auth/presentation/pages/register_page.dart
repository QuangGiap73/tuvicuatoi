import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/router/auth_route_policy.dart';
import '../../../../core/widgets/heritage/heritage_background.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../../core/widgets/heritage/heritage_text_field.dart';
import '../../../support/data/customer_support_launcher.dart';
import '../../../support/domain/customer_support_config.dart';
import '../controllers/auth_controller.dart';
import '../../domain/password_strength.dart';
import '../widgets/heritage_auth_widgets.dart';
import '../widgets/register_parts.dart';

/// AU-04 · Đăng ký tài khoản (thiết kế v15).
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});
  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _referralController = TextEditingController();
  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = _openTerms;

  // State cục bộ của form nằm trong ValueNotifier: gõ mật khẩu hay tick
  // điều khoản chỉ dựng lại đúng widget con đang nghe, không dựng lại cả trang.
  final _strength = ValueNotifier<int>(-1);
  final _acceptedTerms = ValueNotifier<bool>(false);
  final _termsMissing = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _termsTap.dispose();
    _strength.dispose();
    _acceptedTerms.dispose();
    _termsMissing.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(
      authControllerProvider.select((state) => state.isLoading),
    );
    final error = ref.watch(
      authControllerProvider.select(
        (state) => state.hasError ? state.error : null,
      ),
    );
    return HeritageScaffold(
      title: 'Đăng Ký Tài Khoản',
      onBack: () => context.go(_authLocation(context, AppRoute.login)),
      body: HeritageScrollBody(
        child: Column(
          children: [
            const WelcomeGiftBanner(),
            const SizedBox(height: 12),
            HeritageFrame(
              padding: const EdgeInsets.fromLTRB(28, 26, 28, 30),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HeritageTextField(
                        controller: _nameController,
                        label: 'Họ và Tên',
                        hint: 'Nguyễn Văn An',
                        icon: Icons.person_outline_rounded,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        validator: _required,
                      ),
                      const SizedBox(height: 10),
                      HeritageTextField(
                        controller: _emailController,
                        label: 'Email',
                        hint: 'tenban@gmail.com',
                        icon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [
                          AutofillHints.newUsername,
                          AutofillHints.email,
                        ],
                        validator: _emailValidator,
                      ),
                      const SizedBox(height: 10),
                      HeritageTextField(
                        controller: _passwordController,
                        label: 'Mật khẩu (tối thiểu 8 ký tự)',
                        labelTrailing: ValueListenableBuilder<int>(
                          valueListenable: _strength,
                          builder: (_, score, _) => score < 0
                              ? const SizedBox.shrink()
                              : PasswordStrengthLabel(score: score),
                        ),
                        hint: '••••••••',
                        icon: Icons.lock_outline_rounded,
                        obscureText: true,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.newPassword],
                        onChanged: _updatePasswordStrength,
                        validator: _passwordValidator,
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
                      const SizedBox(height: 10),
                      HeritageTextField(
                        controller: _referralController,
                        label: 'Mã giới thiệu (Tùy chọn · +30 Xu)',
                        hint: 'VD: TUVI8899',
                        icon: Icons.card_giftcard_rounded,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => isLoading ? null : _submit(),
                      ),
                      const SizedBox(height: 6),
                      RegisterTermsRow(
                        accepted: _acceptedTerms,
                        missing: _termsMissing,
                        recognizer: _termsTap,
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 6),
                        AuthErrorBanner(error.toString()),
                      ],
                      const SizedBox(height: 10),
                      HeritageCapsButton(
                        label: isLoading
                            ? 'ĐANG TẠO TÀI KHOẢN...'
                            : 'TẠO TÀI KHOẢN & NHẬN 100 XU',
                        expand: true,
                        fontSize: 11.5,
                        letterSpacing: .92,
                        onPressed: isLoading ? null : _submit,
                      ),
                      const SizedBox(height: 18),
                      const HeritageSectionTitle('ĐĂNG KÝ NHANH'),
                      const SizedBox(height: 14),
                      const QuickSignUpRow(),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            AuthTextLink(
              prefix: 'Đã có tài khoản? ',
              link: 'Đăng nhập ngay',
              onTap: isLoading
                  ? null
                  : () => context.go(_authLocation(context, AppRoute.login)),
            ),
          ],
        ),
      ),
    );
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Vui lòng nhập thông tin này'
      : null;

  String? _emailValidator(String? value) {
    if (_required(value) case final error?) return error;
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value!.trim())
        ? null
        : 'Email chưa đúng định dạng';
  }

  String? _passwordValidator(String? value) {
    if (_required(value) case final error?) return error;
    return value!.length >= 8 ? null : 'Mật khẩu cần ít nhất 8 ký tự';
  }

  void _updatePasswordStrength(String value) {
    // ValueNotifier chỉ thông báo khi điểm thật sự đổi.
    _strength.value = value.isEmpty ? -1 : passwordStrengthScore(value);
  }

  Future<void> _openTerms() => ref
      .read(customerSupportLauncherProvider)
      .open(CustomerSupportConfig.termsUri);

  String _authLocation(BuildContext context, String path) {
    final redirect = AuthRoutePolicy.safeRedirect(
      GoRouterState.of(context).uri.queryParameters['redirect'],
    );
    return redirect == null
        ? path
        : '$path?redirect=${Uri.encodeQueryComponent(redirect)}';
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final formValid = _formKey.currentState!.validate();
    if (!_acceptedTerms.value) _termsMissing.value = true;
    if (!formValid || !_acceptedTerms.value) return;
    final referral = _referralController.text.trim();
    await ref
        .read(authControllerProvider.notifier)
        .register(
          fullName: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          referralCode: referral.isEmpty ? null : referral,
        );
  }
}
