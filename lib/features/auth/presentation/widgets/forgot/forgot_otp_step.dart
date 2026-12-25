import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_snack.dart';
import '../../controllers/forgot_password_controller.dart';
import 'forgot_step_card.dart';
import 'otp_code_field.dart';

/// Giây chờ trước khi cho gửi lại mã.
const forgotResendSeconds = 60;

/// Bước 2: nhập mã OTP 6 số, có đếm ngược để gửi lại mã.
class ForgotOtpStep extends ConsumerStatefulWidget {
  const ForgotOtpStep({super.key});

  @override
  ConsumerState<ForgotOtpStep> createState() => _ForgotOtpStepState();
}

class _ForgotOtpStepState extends ConsumerState<ForgotOtpStep> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _code.text;
    if (code.length != 6) {
      showHeritageSnack(context, 'Vui lòng nhập đủ mã OTP 6 số.');
      return;
    }
    FocusScope.of(context).unfocus();
    await ref.read(forgotPasswordControllerProvider.notifier).verifyCode(code);
  }

  Future<void> _resend() async {
    final controller = ref.read(forgotPasswordControllerProvider.notifier);
    final ok = await controller.sendCode(
      ref.read(forgotPasswordControllerProvider).email,
    );
    if (!mounted || !ok) return;
    _code.clear();
    showHeritageSnack(context, 'Đã gửi lại mã xác thực.');
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(
      forgotPasswordControllerProvider.select((s) => s.email),
    );
    final busy = ref.watch(
      forgotPasswordControllerProvider.select((s) => s.isSubmitting),
    );
    final minutes = ref.watch(
      forgotPasswordControllerProvider.select((s) => s.expiresInMinutes),
    );
    return ForgotStepCard(
      icon: Icons.shield_outlined,
      title: 'Nhập Mã OTP 6 Chữ Số',
      children: [
        Text.rich(
          textAlign: TextAlign.center,
          TextSpan(
            style: HeritageText.sans(
              size: 11.5,
              color: HeritageColors.inkLabel,
              height: 1.5,
            ),
            children: [
              const TextSpan(text: 'Mã xác thực đã gửi tới '),
              TextSpan(
                text: email,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: HeritageColors.ink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        OtpCodeField(controller: _code),
        const SizedBox(height: 16),
        _ResendRow(onResend: busy ? null : _resend),
        const SizedBox(height: 4),
        Text(
          minutes == null
              ? 'Hỗ trợ tự động điền từ Mail / SMS iOS & Android'
              : 'Mã có hiệu lực trong $minutes phút · Hỗ trợ tự động điền '
                    'từ Mail / SMS',
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 10.5,
            color: HeritageColors.bronze,
            height: 1.4,
          ),
        ),
        const ForgotStepError(),
        const SizedBox(height: 16),
        HeritageCapsButton(
          label: busy ? 'ĐANG XÁC THỰC...' : 'XÁC THỰC MÃ OTP',
          expand: true,
          fontSize: 11.5,
          letterSpacing: .92,
          trailing: Icons.chevron_right_rounded,
          onPressed: busy ? null : _verify,
        ),
      ],
    );
  }
}

/// "Gửi lại mã xác thực sau 48s", hết giờ thì thành nút "Gửi lại mã". Đồng hồ
/// là state của riêng widget này nên mỗi giây chỉ một dòng chữ được vẽ lại; nó
/// tự đếm lại từ đầu mỗi khi có mã mới ([sendCount] đổi).
class _ResendRow extends ConsumerStatefulWidget {
  const _ResendRow({required this.onResend});

  final VoidCallback? onResend;

  @override
  ConsumerState<_ResendRow> createState() => _ResendRowState();
}

class _ResendRowState extends ConsumerState<_ResendRow> {
  int _left = forgotResendSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _restart() {
    _timer?.cancel();
    _left = forgotResendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _left--);
      if (_left <= 0) timer.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(forgotPasswordControllerProvider.select((s) => s.sendCount), (
      _,
      _,
    ) {
      setState(_restart);
    });
    final style = HeritageText.sans(size: 11.5, color: HeritageColors.inkLabel);
    if (_left > 0) {
      return Text.rich(
        textAlign: TextAlign.center,
        TextSpan(
          style: style,
          children: [
            const TextSpan(text: 'Gửi lại mã xác thực sau '),
            TextSpan(
              text: '${_left}s',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: HeritageColors.crimson,
              ),
            ),
          ],
        ),
      );
    }
    return Semantics(
      button: true,
      label: 'Gửi lại mã xác thực',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onResend,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            'Gửi lại mã xác thực',
            textAlign: TextAlign.center,
            style: style.copyWith(
              fontWeight: FontWeight.w700,
              color: widget.onResend == null
                  ? HeritageColors.inkMuted
                  : HeritageColors.crimson,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ),
    );
  }
}
