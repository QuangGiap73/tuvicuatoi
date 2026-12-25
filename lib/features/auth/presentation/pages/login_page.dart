import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/router/auth_route_policy.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_background.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../../core/widgets/heritage/heritage_text_field.dart';
import '../controllers/auth_controller.dart';
import '../widgets/heritage_auth_widgets.dart';

/// AU-03 · Đăng nhập (thiết kế v15).
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Chỉ theo dõi đúng phần cần: trạng thái tải và lỗi.
    final isLoading = ref.watch(
      authControllerProvider.select((state) => state.isLoading),
    );
    final error = ref.watch(
      authControllerProvider.select(
        (state) => state.hasError ? state.error : null,
      ),
    );
    return HeritageScaffold(
      title: 'Đăng Nhập',
      // Đây là cửa vào của app nên mở lúc khởi động thì không có màn trước để
      // quay lại (đã có "Khám phá với tư cách Khách"); chỉ hiện nút Back khi
      // được mở chồng lên một màn khác (vd. từ tab Ví & Tôi).
      onBack: ModalRoute.of(context)?.canPop == true ? context.pop : null,
      body: HeritageScrollBody(
        child: Column(
          children: [
            HeritageFrame(
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 30),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: AuthSeal()),
                      const SizedBox(height: 12),
                      Text(
                        'Chào Mừng Trở Lại',
                        textAlign: TextAlign.center,
                        style: HeritageText.serif(size: 20),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Đồng bộ trọn vẹn 5 trụ cột & Ví Xu giữa Web và Mobile App',
                        textAlign: TextAlign.center,
                        style: HeritageText.sans(
                          size: 11.5,
                          color: HeritageColors.inkMuted,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const HeritageAppleButton(),
                      if (HeritageAppleButton.isAvailable)
                        const SizedBox(height: 8),
                      const HeritageGoogleButton(),
                      const SizedBox(height: 16),
                      const HeritageSectionTitle('HOẶC DÙNG EMAIL'),
                      const SizedBox(height: 14),
                      HeritageTextField(
                        controller: _emailController,
                        label: 'Email hoặc tên đăng nhập',
                        hint: 'tenban@gmail.com',
                        icon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [
                          AutofillHints.username,
                          AutofillHints.email,
                        ],
                        validator: _required,
                      ),
                      const SizedBox(height: 10),
                      HeritageTextField(
                        controller: _passwordController,
                        label: 'Mật khẩu',
                        hint: '••••••••',
                        icon: Icons.lock_outline_rounded,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: (_) => isLoading ? null : _submit(),
                        validator: _required,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.shield_outlined,
                            size: 14,
                            color: HeritageColors.bronze,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'Mã hóa SSL',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: HeritageText.sans(
                                size: 11,
                                color: HeritageColors.inkMuted,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: isLoading ? null : _openForgotPassword,
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 12,
                              ),
                              child: Text(
                                'Quên mật khẩu?',
                                style: HeritageText.sans(
                                  size: 11,
                                  weight: 700,
                                  color: HeritageColors.crimson,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (error != null) ...[
                        AuthErrorBanner(error.toString()),
                        const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 2),
                      HeritageCapsButton(
                        label: isLoading ? 'ĐANG ĐĂNG NHẬP...' : 'ĐĂNG NHẬP',
                        expand: true,
                        fontSize: 12.5,
                        letterSpacing: 1.5,
                        onPressed: isLoading ? null : _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            AuthTextLink(
              prefix: 'Chưa có tài khoản? ',
              link: 'Đăng ký (+100 Xu)',
              onTap: isLoading
                  ? null
                  : () => context.go(_authLocation(context, AppRoute.register)),
            ),
            const SizedBox(height: 4),
            InkWell(
              onTap: isLoading ? null : () => context.go(AppRoute.home),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Text(
                  'Khám phá trước với tư cách Khách ›',
                  style: HeritageText.sans(
                    size: 11,
                    weight: 500,
                    color: HeritageColors.inkMuted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Vui lòng nhập thông tin này'
      : null;

  String _authLocation(BuildContext context, String path) {
    final redirect = AuthRoutePolicy.safeRedirect(
      GoRouterState.of(context).uri.queryParameters['redirect'],
    );
    return redirect == null
        ? path
        : '$path?redirect=${Uri.encodeQueryComponent(redirect)}';
  }

  void _openForgotPassword() {
    final redirect = AuthRoutePolicy.safeRedirect(
      GoRouterState.of(context).uri.queryParameters['redirect'],
    );
    final query = <String, String>{'email': _emailController.text.trim()};
    if (redirect != null) query['redirect'] = redirect;
    context.push(
      Uri(path: AppRoute.forgotPassword, queryParameters: query).toString(),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(authControllerProvider.notifier)
        .login(
          email: _emailController.text,
          password: _passwordController.text,
        );
  }
}
