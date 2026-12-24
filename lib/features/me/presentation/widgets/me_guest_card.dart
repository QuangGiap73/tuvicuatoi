import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_seal.dart';
import '../me_actions.dart';

/// Thẻ mời khách đăng nhập / đăng ký (khách không có ví hay hồ sơ).
class MeGuestCard extends StatelessWidget {
  const MeGuestCard({super.key});

  @override
  Widget build(BuildContext context) => HeritageDarkPanel(
    padding: const EdgeInsets.fromLTRB(24, 26, 24, 28),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const HeritageSeal(icon: HeritageIcons.lotusSmall, size: 48),
        const SizedBox(height: 12),
        Text(
          'Chào mừng đến Tử Vi Của Tôi',
          textAlign: TextAlign.center,
          style: HeritageText.serif(size: 16, color: const Color(0xFFFFF9EC)),
        ),
        const SizedBox(height: 6),
        Text(
          'Đăng nhập để xem số dư Xu, điểm danh, lưu lá số và đồng bộ dữ liệu giữa các thiết bị.',
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 11.5,
            weight: 400,
            color: const Color(0xCCF7F1E5),
            height: 1.45,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: HeritageCapsButton(
                label: 'Đăng nhập',
                expand: true,
                horizontalPadding: 12,
                onPressed: () => MeActions.login(context),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: HeritageCapsButton(
                label: 'Đăng ký',
                tone: HeritageTone.gold,
                expand: true,
                horizontalPadding: 12,
                onPressed: () => MeActions.register(context),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
