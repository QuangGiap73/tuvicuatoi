import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../ai_chat/presentation/state/ai_chat_launcher_suppression.dart';

/// Bảng xác nhận xóa tài khoản. Trả `true` chỉ khi bấm "Xóa vĩnh viễn"; đóng
/// bảng, "Giữ lại tài khoản" hay chạm ra ngoài đều là `false`.
Future<bool> showDeleteAccountSheet(BuildContext context) async {
  final container = ProviderScope.containerOf(context);
  // Nút AI nổi nằm trên mọi route nên sẽ che các nút ở đáy bảng.
  container.read(aiChatLauncherSuppressionProvider.notifier).acquire();
  // Dựng sẵn một lần: `builder` bị gọi lại mỗi khung hình hoạt ảnh.
  const sheet = _DeleteAccountSheet();
  final result =
      await showModalBottomSheet<bool>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => sheet,
      ).whenComplete(
        () => container
            .read(aiChatLauncherSuppressionProvider.notifier)
            .release(),
      );
  return result ?? false;
}

class _DeleteAccountSheet extends StatelessWidget {
  const _DeleteAccountSheet();

  @override
  Widget build(BuildContext context) => HeritageSheetFrame(
    title: 'Xóa tài khoản vĩnh viễn?',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Thao tác này không thể hoàn tác. Tài khoản, hồ sơ, lá số và lịch sử '
          'AI Chat của bạn sẽ bị xóa.',
          style: HeritageText.sans(
            size: 12.5,
            color: HeritageColors.inkLabel,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 10),
        for (final line in const [
          'Bạn sẽ bị đăng xuất khỏi thiết bị này.',
          'Một số chứng từ giao dịch có thể được lưu theo yêu cầu pháp luật.',
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.circle,
                    size: 6,
                    color: HeritageColors.crimson,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    line,
                    style: HeritageText.sans(
                      size: 11.5,
                      color: HeritageColors.inkMuted,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        HeritageCapsButton(
          label: 'GIỮ LẠI TÀI KHOẢN',
          expand: true,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        const SizedBox(height: 8),
        HeritageCapsButton(
          label: 'XÓA VĨNH VIỄN',
          tone: HeritageTone.gold,
          expand: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
}
