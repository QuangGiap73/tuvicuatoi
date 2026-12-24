import 'package:flutter/material.dart';

import '../../../../core/avatar/avatar_frame.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_avatar.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';

/// Một ô trong bộ sưu tập khung: nhãn Đã mở / VIP, dấu tích khi đang chọn,
/// avatar mẫu, tên khung và dòng trạng thái.
class AvatarFrameCard extends StatelessWidget {
  const AvatarFrameCard({
    required this.frame,
    required this.unlocked,
    required this.selected,
    required this.worn,
    required this.avatarUrl,
    required this.initial,
    required this.onTap,
    super.key,
  });

  final AvatarFrame frame;
  final bool unlocked;

  /// Đang được xem thử (có dấu tích).
  final bool selected;

  /// Đang đeo thật (đã lưu trên máy chủ).
  final bool worn;
  final String? avatarUrl;
  final String? initial;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: '${frame.title}, ${unlocked ? 'đã mở' : 'cần mở khóa'}',
    excludeSemantics: true,
    child: HeritageFrame(
      style: HeritageFrameStyle.cardCompact,
      fillWidth: true,
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
      onTap: onTap,
      child: Column(
        children: [
          Row(
            children: [
              _Badge(unlocked: unlocked),
              const Spacer(),
              if (selected)
                const _Check()
              else if (!unlocked)
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 16,
                  color: HeritageColors.bronze,
                ),
            ],
          ),
          const SizedBox(height: 6),
          HeritageAvatar(
            size: 66,
            frame: frame,
            url: avatarUrl,
            initial: initial,
          ),
          const SizedBox(height: 8),
          Text(
            frame.title,
            textAlign: TextAlign.center,
            style: HeritageText.serif(
              size: 12.5,
              color: HeritageColors.crimson,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            worn
                ? 'Đang đeo'
                : unlocked
                ? 'Chạm để thử ngay'
                : 'Chạm để xem thử',
            textAlign: TextAlign.center,
            style: HeritageText.sans(size: 10, color: HeritageColors.inkMuted),
          ),
        ],
      ),
    ),
  );
}

class _Badge extends StatelessWidget {
  const _Badge({required this.unlocked});

  final bool unlocked;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: unlocked ? const Color(0x298B6933) : HeritageColors.crimson,
      borderRadius: BorderRadius.circular(9),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      child: Text(
        unlocked ? 'ĐÃ MỞ' : 'VIP',
        style: HeritageText.sans(
          size: 9,
          weight: 700,
          color: unlocked ? HeritageColors.crimson : const Color(0xFFF5D98E),
        ),
      ),
    ),
  );
}

class _Check extends StatelessWidget {
  const _Check();

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: HeritageColors.crimson,
    ),
    child: const Icon(Icons.check_rounded, size: 13, color: Color(0xFFF5D98E)),
  );
}
