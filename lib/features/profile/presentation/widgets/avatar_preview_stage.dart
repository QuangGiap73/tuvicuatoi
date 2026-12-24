import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/avatar/avatar_frame.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_avatar.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../avatar_actions.dart';
import '../controllers/avatar_update_controller.dart';
import '../providers/avatar_frame_providers.dart';

/// Khung "Xem trước trực tiếp toàn ứng dụng": avatar thật của người dùng đeo
/// khung đang xem thử, tên khung, trạng thái và nút đổi ảnh.
class AvatarPreviewStage extends ConsumerWidget {
  const AvatarPreviewStage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final frame = ref.watch(
      avatarFrameControllerProvider.select((s) => s.preview),
    );
    final saved = ref.watch(currentAvatarFrameProvider);
    final unlocked = ref.watch(avatarFramesUnlockedProvider);
    final upload = ref.watch(
      avatarUpdateControllerProvider.select(
        (s) => (preview: s.previewPath, busy: s.isBusy),
      ),
    );
    final identity = ref.watch(avatarIdentityProvider);
    return RepaintBoundary(
      child: HeritageFrame(
        fillWidth: true,
        padding: const EdgeInsets.fromLTRB(36, 30, 36, 40),
        child: Column(
          children: [
            Text(
              'XEM TRƯỚC TRỰC TIẾP TOÀN ỨNG DỤNG',
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 10,
                weight: 700,
                color: const Color(0xFF8B6933),
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 14),
            Stack(
              alignment: Alignment.center,
              children: [
                HeritageAvatar(
                  size: 96,
                  frame: frame,
                  url: identity.url,
                  initial: identity.initial,
                  previewPath: upload.busy && upload.preview != null
                      ? ResizeImage(
                          FileImage(File(upload.preview!)),
                          width: 288,
                        )
                      : null,
                ),
                if (upload.busy)
                  const SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Color(0xFFF5DC93),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              frame.title,
              textAlign: TextAlign.center,
              style: HeritageText.serif(
                size: 16,
                color: HeritageColors.crimson,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              frame.subtitle,
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 11,
                color: const Color(0xFF5B4A41),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _status(frame, saved, unlocked),
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 10.5,
                weight: 600,
                color: HeritageColors.bronze,
              ),
            ),
            const SizedBox(height: 16),
            HeritageCapsButton(
              label: 'Chọn Ảnh / Cắt 1:1',
              tone: HeritageTone.gold,
              leading: Icons.photo_camera_outlined,
              onPressed: upload.busy
                  ? null
                  : () => changeAvatarPhoto(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  static String _status(AvatarFrame frame, AvatarFrame saved, bool unlocked) {
    if (!frame.isUnlocked(unlockedAll: unlocked)) {
      return 'Khung VIP · cần mở khóa';
    }
    return frame == saved
        ? 'Đang áp dụng cho Hồ Sơ & Lá Số'
        : 'Đang xem thử · chưa áp dụng';
  }
}
