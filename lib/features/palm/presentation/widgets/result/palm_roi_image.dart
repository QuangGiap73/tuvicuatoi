import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';

/// Ảnh vùng bàn tay (ROI 512×512) từ đường dẫn có chữ ký. Dùng chung cho bản
/// đồ đường chỉ tay và màn chấm nốt ruồi.
///
/// * [url] `null`: biểu tượng "không có ảnh".
/// * Tải lỗi (thường do đường dẫn hết hạn): báo [onFailed] và hiện nút "Tải
///   lại ảnh" gọi [onReload].
class PalmRoiImage extends StatelessWidget {
  const PalmRoiImage({
    required this.url,
    required this.onFailed,
    required this.onReload,
    super.key,
  });

  final String? url;
  final VoidCallback onFailed;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    if (url == null) return const _ImageMissing();
    return Image.network(
      url,
      fit: BoxFit.cover,
      // Ảnh ROI chỉ 512×512; giải mã đúng cỡ này là đủ cho cả khi phóng to.
      cacheWidth: 768,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: HeritageColors.ritualGoldSoft,
                ),
              ),
            ),
      errorBuilder: (_, _, _) {
        onFailed();
        return _ImageError(onReload: onReload);
      },
    );
  }
}

class _ImageMissing extends StatelessWidget {
  const _ImageMissing();

  @override
  Widget build(BuildContext context) => const Center(
    child: Icon(
      Icons.image_not_supported_outlined,
      color: HeritageColors.ritualText,
    ),
  );
}

class _ImageError extends StatelessWidget {
  const _ImageError({required this.onReload});

  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) => Center(
    child: TextButton.icon(
      onPressed: onReload,
      icon: const Icon(
        Icons.refresh_rounded,
        size: 18,
        color: HeritageColors.ritualGoldSoft,
      ),
      label: Text(
        'Tải lại ảnh',
        style: HeritageText.sans(
          size: 11,
          weight: 700,
          color: HeritageColors.ritualGoldSoft,
        ),
      ),
    ),
  );
}
