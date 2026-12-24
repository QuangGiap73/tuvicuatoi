import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/avatar/avatar_frame.dart';
import '../providers/avatar_frame_providers.dart';
import 'avatar_frame_card.dart';

/// Lưới 2×2 các khung Hoàng Gia. Chạm một ô chỉ đổi khung xem thử.
///
/// Bản thân lưới không theo dõi state nào; mỗi ô tự theo dõi đúng phần của mình
/// nên khi đổi khung xem thử chỉ hai ô (cũ và mới) dựng lại.
class AvatarFrameGrid extends StatelessWidget {
  const AvatarFrameGrid({super.key});

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final frames = AvatarFrame.values;
    return Column(
      children: [
        for (var i = 0; i < frames.length; i += 2) ...[
          if (i > 0) const SizedBox(height: _gap),
          // Hai thẻ cùng hàng luôn cao bằng nhau dù tên khung dài ngắn khác nhau.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _FrameCell(frames[i])),
                const SizedBox(width: _gap),
                Expanded(
                  child: i + 1 < frames.length
                      ? _FrameCell(frames[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _FrameCell extends ConsumerWidget {
  const _FrameCell(this.frame);

  final AvatarFrame frame;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      avatarFrameControllerProvider.select((s) => s.preview == frame),
    );
    final worn = ref.watch(
      currentAvatarFrameProvider.select((f) => f == frame),
    );
    final unlocked = ref.watch(
      avatarFramesUnlockedProvider.select(
        (all) => frame.isUnlocked(unlockedAll: all),
      ),
    );
    final identity = ref.watch(avatarIdentityProvider);
    // Mỗi thẻ có lớp vẽ riêng: đổi dấu tích ở thẻ này không bắt các thẻ khác
    // (khung 9 mảnh + bóng mờ) phải vẽ lại.
    return RepaintBoundary(
      child: AvatarFrameCard(
        frame: frame,
        unlocked: unlocked,
        selected: selected,
        worn: worn,
        avatarUrl: identity.url,
        initial: identity.initial,
        onTap: () {
          HapticFeedback.selectionClick();
          ref.read(avatarFrameControllerProvider.notifier).preview(frame);
        },
      ),
    );
  }
}
