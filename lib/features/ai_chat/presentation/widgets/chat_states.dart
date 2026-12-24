import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_seal.dart';

/// Đang kiểm tra phiên đăng nhập / đang tải lá số và lịch sử.
class ChatLoadingState extends StatelessWidget {
  const ChatLoadingState({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox.square(
          dimension: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: HeritageColors.crimson,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 12,
            weight: 600,
            color: HeritageColors.inkMuted,
          ),
        ),
      ],
    ),
  );
}

/// Chưa chọn lá số nào: AI cần dữ liệu lá số để luận giải.
class ChatNoChartState extends StatelessWidget {
  const ChatNoChartState({required this.onPick, super.key});

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const HeritageSeal(icon: HeritageIcons.lotusSmall, size: 56),
          const SizedBox(height: 14),
          Text(
            'Chọn lá số để bắt đầu',
            style: HeritageText.serif(size: 17, color: HeritageColors.crimson),
          ),
          const SizedBox(height: 6),
          Text(
            'Quốc sư cần dữ liệu lá số để luận giải đúng cho bạn.',
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 12,
              color: HeritageColors.inkMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          HeritageCapsButton(label: 'Chọn lá số', onPressed: onPick),
        ],
      ),
    ),
  );
}

/// Chưa đăng nhập: chat cần tài khoản để dùng đúng lá số và lưu lịch sử.
class ChatLoginRequired extends StatelessWidget {
  const ChatLoginRequired({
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
              'Đăng nhập để trò chuyện',
              textAlign: TextAlign.center,
              style: HeritageText.serif(
                size: 17,
                color: HeritageColors.crimson,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Đăng nhập giúp Quốc sư dùng đúng lá số của bạn, lưu riêng lịch '
              'sử trò chuyện và đồng bộ quyền lợi tài khoản.',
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
