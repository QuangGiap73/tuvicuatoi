import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/avatar/avatar_frame.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../controllers/avatar_frame_controller.dart';
import '../state/avatar_frame_state.dart';

/// Khung đang đeo của tài khoản. Chỉ báo đổi khi khung thực sự đổi, nên avatar
/// ở Trang chủ / Ví & Tôi không dựng lại vì các thay đổi khác của hồ sơ.
final currentAvatarFrameProvider = Provider<AvatarFrame>(
  (ref) => ref.watch(
    authControllerProvider.select(
      (s) => AvatarFrame.fromId(s.asData?.value?.user.avatarFrameId),
    ),
  ),
);

/// Máy chủ đã mở cả bộ khung cho tài khoản này chưa.
final avatarFramesUnlockedProvider = Provider<bool>(
  (ref) => ref.watch(
    authControllerProvider.select(
      (s) => s.asData?.value?.user.hasUnlockedAvatarFrames ?? false,
    ),
  ),
);

/// Ảnh và chữ cái đầu để vẽ avatar. Là record nên chỉ báo đổi khi một trong hai
/// thực sự đổi; các thay đổi khác của hồ sơ (Xu, gói...) không làm avatar dựng
/// lại.
typedef AvatarIdentity = ({String? url, String? initial});

final avatarIdentityProvider = Provider<AvatarIdentity>(
  (ref) => ref.watch(
    authControllerProvider.select((s) {
      final user = s.asData?.value?.user;
      final name = (user?.fullName ?? '').trim();
      return (
        url: user?.avatarUrl,
        initial: name.isEmpty
            ? null
            : String.fromCharCode(name.runes.first).toUpperCase(),
      );
    }),
  ),
);

final avatarFrameControllerProvider =
    NotifierProvider.autoDispose<AvatarFrameController, AvatarFrameState>(
      AvatarFrameController.new,
    );
