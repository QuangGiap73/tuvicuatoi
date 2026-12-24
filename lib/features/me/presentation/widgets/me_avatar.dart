import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/heritage/heritage_avatar.dart';
import '../../../profile/presentation/controllers/avatar_update_controller.dart';
import '../../../profile/presentation/providers/avatar_frame_providers.dart';
import '../../domain/me_profile.dart';
import '../providers/me_providers.dart';
import '../me_actions.dart';

/// Avatar trên thẻ tài khoản: chạm để đổi ảnh; trong lúc tải lên hiện ảnh vừa
/// chọn kèm vòng quay. Chỉ widget này theo dõi trạng thái tải ảnh, nên các
/// phần khác của trang không dựng lại.
class MeAvatar extends ConsumerWidget {
  const MeAvatar({super.key});

  static const double size = 58;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(meProfileProvider);
    final upload = ref.watch(
      avatarUpdateControllerProvider.select(
        (s) => (preview: s.previewPath, busy: s.isBusy),
      ),
    );
    final preview = upload.preview;
    return Semantics(
      button: true,
      label: 'Đổi ảnh đại diện',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: upload.busy ? null : () => MeActions.changeAvatar(context, ref),
        child: Stack(
          alignment: Alignment.center,
          children: [
            HeritageAvatar(
              size: size,
              frame: ref.watch(currentAvatarFrameProvider),
              url: profile?.avatarUrl,
              initial: profile == null ? null : meInitial(profile.name),
              previewPath: upload.busy && preview != null
                  ? ResizeImage(FileImage(File(preview)), width: 192)
                  : null,
            ),
            if (upload.busy)
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Color(0xFFF5DC93),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
