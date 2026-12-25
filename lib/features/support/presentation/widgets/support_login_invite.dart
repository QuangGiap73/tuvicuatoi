import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_seal.dart';

/// Khách chưa đăng nhập: chat với CSKH cần tài khoản để gắn đúng đơn/quyền lợi.
/// FAQ và hotline/Zalo/email vẫn dùng được không cần đăng nhập.
class SupportLoginInvite extends StatelessWidget {
  const SupportLoginInvite({
    required this.onLogin,
    required this.onRegister,
    super.key,
  });

  final VoidCallback onLogin;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: HeritageFrame(
        style: HeritageFrameStyle.cardCompact,
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(26, 24, 26, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const HeritageSeal(icon: HeritageIcons.lotusSmall, size: 56),
            const SizedBox(height: 14),
            Text(
              'Đăng nhập để chat với CSKH',
              textAlign: TextAlign.center,
              style: HeritageText.serif(
                size: 17,
                color: HeritageColors.crimson,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Đăng nhập để đội hỗ trợ biết đúng tài khoản, đơn nạp Xu và gói '
              'VIP của bạn. Bạn vẫn xem được FAQ và liên hệ qua hotline, Zalo, '
              'email ở tab "Câu Hỏi FAQ".',
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 12,
                color: HeritageColors.inkMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            HeritageCapsButton(
              label: 'Đăng nhập',
              expand: true,
              onPressed: onLogin,
            ),
            const SizedBox(height: 10),
            HeritageCapsButton(
              label: 'Chưa có tài khoản? Đăng ký',
              tone: HeritageTone.gold,
              expand: true,
              onPressed: onRegister,
            ),
          ],
        ),
      ),
    ),
  );
}
