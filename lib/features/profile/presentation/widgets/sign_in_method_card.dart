import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_background.dart';
import '../../../../core/widgets/heritage/heritage_controls.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../domain/password_change_form.dart';

/// Thay cho form đổi mật khẩu với tài khoản đăng nhập bằng Google/Apple: loại
/// tài khoản này không có mật khẩu trên máy chủ nên không có gì để đổi.
class SignInMethodCard extends StatelessWidget {
  const SignInMethodCard({required this.method, super.key});

  final SignInMethod method;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    fillWidth: true,
    padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
    child: Column(
      children: [
        const HeritageSectionTitle('PHƯƠNG THỨC ĐĂNG NHẬP'),
        const SizedBox(height: 16),
        HeritageFrame(
          style: HeritageFrameStyle.field,
          shadow: false,
          fillWidth: true,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              const HeritageIconBadge(
                icon: Icons.verified_user_outlined,
                light: true,
                size: 34,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Đang đăng nhập bằng ${method.label}',
                      style: HeritageText.sans(
                        size: 12.5,
                        weight: 700,
                        color: HeritageColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tài khoản này không có mật khẩu riêng trên Tử Vi Của Tôi '
                      'nên không cần đổi mật khẩu. Bảo mật do ${method.label} '
                      'đảm nhiệm.',
                      style: HeritageText.sans(
                        size: 11,
                        color: HeritageColors.inkMuted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
