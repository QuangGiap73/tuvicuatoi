import 'package:flutter/material.dart';

import '../../avatar/avatar_frame.dart';
import '../../theme/heritage_tokens.dart';

/// Avatar tròn đỏ trong vòng sen vàng. Có ảnh thì dùng ảnh (giải mã đúng cỡ
/// hiển thị để tiết kiệm bộ nhớ), lỗi hoặc không có thì hiện chữ cái đầu.
/// [size] là đường kính cả vòng sen; ảnh nằm trong lõi ~71% ở giữa.
class HeritageAvatar extends StatelessWidget {
  const HeritageAvatar({
    this.url,
    this.initial,
    this.size = 42,
    this.previewPath,
    this.frame = AvatarFrame.lotus,
    super.key,
  });

  final String? url;

  /// Chữ cái đầu của tên; null = hiện biểu tượng người.
  final String? initial;
  final double size;

  /// Đường dẫn ảnh cục bộ vừa chọn, hiện tạm trong lúc tải lên.
  final ImageProvider? previewPath;

  /// Khung Hoàng Gia đang đeo (mặc định: Liên Hoa Hoàng Kim).
  final AvatarFrame frame;

  @override
  Widget build(BuildContext context) {
    final core = size * .71;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final fallback = _Initial(initial, core);
    final photo = previewPath != null
        ? Image(image: previewPath!, fit: BoxFit.cover)
        : url == null || url!.isEmpty
        ? fallback
        : Image.network(
            url!,
            fit: BoxFit.cover,
            cacheWidth: (core * dpr).ceil(),
            errorBuilder: (_, _, _) => fallback,
            loadingBuilder: (_, child, progress) =>
                progress == null ? child : fallback,
          );
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipOval(
              child: SizedBox(width: core, height: core, child: photo),
            ),
            IgnorePointer(
              child: Image(
                // Giải mã đúng cỡ hiển thị để khung to không tốn bộ nhớ.
                image: ResizeImage(
                  AssetImage(frame.asset),
                  width: (size * dpr).ceil(),
                ),
                width: size,
                height: size,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial(this.letter, this.core);
  final String? letter;
  final double core;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF7D1E16), Color(0xFF3B0D09)],
      ),
    ),
    child: Center(
      child: letter == null
          ? Icon(
              Icons.person_rounded,
              size: core * .53,
              color: const Color(0xFFF0D388),
            )
          : Text(
              letter!,
              style: HeritageText.serif(
                size: core * .43,
                color: const Color(0xFFF0D388),
              ),
            ),
    ),
  );
}
