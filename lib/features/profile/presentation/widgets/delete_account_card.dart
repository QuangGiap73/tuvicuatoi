import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../controllers/account_settings_controller.dart';

/// "Vùng Nguy Hiểm": nút xóa tài khoản vĩnh viễn. Chỉ bấm nút mới gọi
/// [onDelete]; việc xác nhận nằm ở bảng xác nhận do trang mở.
class DeleteAccountCard extends ConsumerWidget {
  const DeleteAccountCard({required this.onDelete, super.key});

  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deleting = ref.watch(
      accountSettingsControllerProvider.select((s) => s.isDeletingAccount),
    );
    return HeritageFrame(
      style: HeritageFrameStyle.cardDark,
      fillWidth: true,
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 18,
                color: HeritageColors.goldHighlight,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Vùng Nguy Hiểm',
                  style: HeritageText.serif(
                    size: 14,
                    weight: 700,
                    color: HeritageColors.goldHighlight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Xóa vĩnh viễn tài khoản, hồ sơ, lá số và lịch sử AI Chat khỏi máy '
            'chủ. Một số chứng từ giao dịch có thể được giữ lại nếu pháp luật '
            'yêu cầu.',
            style: HeritageText.sans(
              size: 11.5,
              color: HeritageColors.onDarkGold.withValues(alpha: .9),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          HeritageCapsButton(
            label: deleting
                ? 'ĐANG XÓA TÀI KHOẢN...'
                : 'XÓA TÀI KHOẢN VĨNH VIỄN',
            expand: true,
            fontSize: 11,
            letterSpacing: .8,
            leading: Icons.delete_outline_rounded,
            onPressed: deleting ? null : onDelete,
          ),
        ],
      ),
    );
  }
}
