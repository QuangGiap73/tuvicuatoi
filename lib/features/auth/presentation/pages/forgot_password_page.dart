import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/router/auth_route_policy.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../controllers/forgot_password_controller.dart';
import '../state/forgot_password_state.dart';
import '../widgets/forgot/forgot_email_step.dart';
import '../widgets/forgot/forgot_new_password_step.dart';
import '../widgets/forgot/forgot_otp_step.dart';
import '../widgets/forgot/forgot_step_chips.dart';

/// AU-05 · Quên mật khẩu, 3 bước: email → mã OTP → mật khẩu mới.
class ForgotPasswordPage extends ConsumerWidget {
  const ForgotPasswordPage({this.initialEmail = '', super.key});

  final String initialEmail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Trang chỉ cần biết đang ở bước nào; từng bước tự theo dõi phần của nó.
    final step = ref.watch(
      forgotPasswordControllerProvider.select((s) => s.step),
    );
    return HeritageScaffold(
      title: 'Quên Mật Khẩu',
      showPetals: false,
      onBack: () => _leave(context),
      body: HeritageScrollBody(
        child: Column(
          children: [
            ForgotStepChips(
              step: step,
              onBack: ref
                  .read(forgotPasswordControllerProvider.notifier)
                  .backTo,
            ),
            const SizedBox(height: 16),
            switch (step) {
              ForgotPasswordStep.email => ForgotEmailStep(
                initialEmail: _emailFor(ref),
              ),
              ForgotPasswordStep.otp => const ForgotOtpStep(),
              ForgotPasswordStep.newPassword => ForgotNewPasswordStep(
                onDone: () => _finish(context),
              ),
            },
          ],
        ),
      ),
    );
  }

  /// Quay lại bước 1 thì giữ email đã nhập; lần đầu dùng email gợi ý.
  String _emailFor(WidgetRef ref) {
    final typed = ref.read(forgotPasswordControllerProvider).email;
    return typed.isNotEmpty ? typed : initialEmail;
  }

  void _leave(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(_loginLocation(context));

  void _finish(BuildContext context) {
    // Thông báo gắn vào ScaffoldMessenger của ứng dụng nên vẫn hiện sau khi
    // chuyển màn.
    showHeritageSnack(
      context,
      'Đặt lại mật khẩu thành công. Bạn có thể đăng nhập ngay.',
    );
    _leave(context);
  }

  String _loginLocation(BuildContext context) {
    final redirect = AuthRoutePolicy.safeRedirect(
      GoRouterState.of(context).uri.queryParameters['redirect'],
    );
    return redirect == null
        ? AppRoute.login
        : '${AppRoute.login}?redirect=${Uri.encodeQueryComponent(redirect)}';
  }
}
