import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/palm_photo_policy.dart';

/// Khung gỗ gụ viền vàng đựng ảnh bàn tay. Ảnh luôn hiện trọn (không cắt) để
/// người dùng kiểm tra đúng cái sẽ được gửi đi.
class PalmPhotoFrame extends StatelessWidget {
  const PalmPhotoFrame({
    required this.path,
    this.caption,
    this.zoomable = false,
    this.overlay,
    this.footer,
    super.key,
  });

  final String? path;

  /// Dòng chữ vàng phía trên ảnh ("BẢN GHI SINH TRẮC").
  final String? caption;

  /// Cho phép chụm hai ngón để phóng to (kiểm tra độ rõ của vân tay).
  final bool zoomable;

  /// Lớp phủ trên ảnh (tia quét). Không nhận chạm.
  final Widget? overlay;

  /// Nhãn đặt đè lên đáy khung (kích thước ảnh, trạng thái).
  final Widget? footer;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.cardDark,
    fillWidth: true,
    padding: const EdgeInsets.fromLTRB(26, 22, 26, 22),
    child: Column(
      children: [
        if (caption != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              caption!,
              style: HeritageText.sans(
                size: 9.5,
                weight: 700,
                color: HeritageColors.ritualGold,
                letterSpacing: 1.9,
              ),
            ),
          ),
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ColoredBox(
                  color: const Color(0x33000000),
                  child: _Photo(path: path, zoomable: zoomable),
                ),
              ),
              if (overlay != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: overlay,
                ),
              if (footer != null)
                Align(alignment: Alignment.bottomCenter, child: footer),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Photo extends StatelessWidget {
  const _Photo({required this.path, required this.zoomable});

  final String? path;
  final bool zoomable;

  @override
  Widget build(BuildContext context) {
    final path = this.path;
    if (path == null) return const SizedBox.shrink();
    // Ảnh đã được thu nhỏ khi chọn; giới hạn giải mã để ảnh lớn bất thường
    // (một số máy bỏ qua maxWidth) không ngốn bộ nhớ.
    final image = Image.file(
      File(path),
      fit: BoxFit.contain,
      cacheWidth: PalmPhotoPolicy.maxDimension.toInt(),
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(
          Icons.broken_image_outlined,
          color: HeritageColors.ritualText,
        ),
      ),
    );
    if (!zoomable) return image;
    return InteractiveViewer(minScale: 1, maxScale: 4, child: image);
  }
}
