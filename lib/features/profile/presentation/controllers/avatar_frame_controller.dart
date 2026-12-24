import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/avatar/avatar_frame.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/profile_repository.dart';
import '../providers/avatar_frame_providers.dart';
import '../state/avatar_frame_state.dart';

class AvatarFrameController extends Notifier<AvatarFrameState> {
  @override
  AvatarFrameState build() =>
      AvatarFrameState(preview: ref.read(currentAvatarFrameProvider));

  /// Xem thử một khung (kể cả khung chưa mở khoá); chưa lưu gì lên máy chủ.
  void preview(AvatarFrame frame) {
    if (state.isSaving) return;
    state = state.copyWith(preview: frame, clearError: true);
  }

  /// Lưu khung đang xem thử. Trả true khi khung đã được áp dụng.
  Future<bool> apply() async {
    if (state.isSaving) return false;
    final frame = state.preview;
    final unlocked = ref.read(avatarFramesUnlockedProvider);
    if (!frame.isUnlocked(unlockedAll: unlocked)) return false;
    if (frame == ref.read(currentAvatarFrameProvider)) return true;
    // Lấy sẵn trước khi chờ mạng: người dùng có thể rời trang giữa chừng, nhưng
    // máy chủ vẫn đã lưu nên phiên đăng nhập (toàn cục) vẫn phải cập nhật.
    final repository = ref.read(profileRepositoryProvider);
    final auth = ref.read(authControllerProvider.notifier);
    state = state.copyWith(status: AvatarFrameStatus.saving, clearError: true);
    try {
      final saved = await repository.updateAvatarFrame(frame);
      auth.applyAvatarFrame(frameId: saved.frameId, unlocked: saved.unlocked);
      if (ref.mounted) state = state.copyWith(status: AvatarFrameStatus.idle);
      return true;
    } catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: AvatarFrameStatus.failure,
        errorMessage: error.toString(),
      );
      return false;
    }
  }
}
