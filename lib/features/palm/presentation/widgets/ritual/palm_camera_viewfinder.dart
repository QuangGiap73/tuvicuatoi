import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../state/palm_camera_state.dart';
import '../../providers/palm_camera_provider.dart';
import 'palm_hand_guide.dart';
import 'palm_ritual_chip.dart';

/// Khung ngắm: hình xem trước camera + khung căn bàn tay, hoặc bảng trạng thái
/// khi camera chưa mở được.
class PalmCameraViewfinder extends ConsumerWidget {
  const PalmCameraViewfinder({
    required this.onGallery,
    required this.onSystemCamera,
    super.key,
  });

  final VoidCallback onGallery;
  final VoidCallback onSystemCamera;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(palmCameraProvider.select((s) => s.status));
    return HeritageFrame(
      style: HeritageFrameStyle.cardDark,
      fillWidth: true,
      padding: const EdgeInsets.all(24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(
          color: const Color(0x55000000),
          child: status == PalmCameraStatus.ready
              ? const _Live()
              : _StatusPanel(
                  status: status,
                  onGallery: onGallery,
                  onSystemCamera: onSystemCamera,
                ),
        ),
      ),
    );
  }
}

class _Live extends ConsumerWidget {
  const _Live();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(palmCameraProvider.select((s) => s.session));
    if (session == null) return const SizedBox.shrink();
    return Stack(
      fit: StackFit.expand,
      children: [
        // Hình xem trước tự vẽ lại theo camera; bọc riêng để các lớp phủ phía
        // trên (đổi hiếm) không bị kéo theo.
        RepaintBoundary(
          child: LayoutBuilder(
            builder: (context, box) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) => ref
                  .read(palmCameraProvider.notifier)
                  .focusAt(
                    Offset(
                      (details.localPosition.dx / box.maxWidth).clamp(0, 1),
                      (details.localPosition.dy / box.maxHeight).clamp(0, 1),
                    ),
                  ),
              child: FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: session.aspectRatio * 1000,
                  height: 1000,
                  child: session.buildPreview(),
                ),
              ),
            ),
          ),
        ),
        Consumer(
          builder: (_, ref, _) => PalmHandGuide(
            flipped: ref.watch(palmCameraProvider.select((s) => s.flipped)),
          ),
        ),
        const Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.only(top: 12),
            child: PalmRitualChip('KHUNG CĂN BÀN TAY'),
          ),
        ),
        const Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: _Caption(),
          ),
        ),
      ],
    );
  }
}

class _Caption extends ConsumerWidget {
  const _Caption();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (counting, capturing) = ref.watch(
      palmCameraProvider.select((s) => (s.counting, s.capturing)),
    );
    return PalmRitualChip(
      capturing
          ? 'Đang lưu ảnh…'
          : counting
          ? 'Giữ yên… sẽ chụp sau 1,5 giây'
          : 'Đặt bàn tay vào khung rồi chạm nút chụp',
      icon: Icons.auto_awesome_outlined,
      maxLines: 2,
    );
  }
}

class _StatusPanel extends ConsumerWidget {
  const _StatusPanel({
    required this.status,
    required this.onGallery,
    required this.onSystemCamera,
  });

  final PalmCameraStatus status;
  final VoidCallback onGallery;
  final VoidCallback onSystemCamera;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(palmCameraProvider.notifier);
    final fallbacks = [
      HeritageCapsButton(
        label: 'Chọn ảnh từ thư viện',
        expand: true,
        tone: HeritageTone.gold,
        onPressed: onGallery,
      ),
      HeritageCapsButton(
        label: 'Dùng camera hệ thống',
        expand: true,
        tone: HeritageTone.obsidian,
        onPressed: onSystemCamera,
      ),
    ];
    final (
      IconData icon,
      String message,
      List<Widget> actions,
    ) = switch (status) {
      PalmCameraStatus.starting => (
        Icons.photo_camera_outlined,
        'Đang mở camera…',
        const <Widget>[],
      ),
      PalmCameraStatus.paused => (
        Icons.pause_circle_outline_rounded,
        'Camera đã tạm nghỉ để đỡ nóng máy và tốn pin.',
        [
          HeritageCapsButton(
            label: 'Chạm để tiếp tục',
            expand: true,
            leading: Icons.play_arrow_rounded,
            onPressed: controller.resume,
          ),
        ],
      ),
      PalmCameraStatus.denied => (
        Icons.no_photography_outlined,
        'Ứng dụng chưa được cấp quyền camera. Hãy bật quyền Camera trong '
            'Cài đặt của điện thoại, hoặc chọn ảnh có sẵn.',
        fallbacks,
      ),
      PalmCameraStatus.unavailable => (
        Icons.no_photography_outlined,
        'Máy này không có camera dùng được. Bạn vẫn có thể chọn ảnh có sẵn.',
        fallbacks,
      ),
      _ => (
        Icons.error_outline_rounded,
        'Camera gặp sự cố. Hãy thử lại hoặc chọn ảnh có sẵn.',
        [
          HeritageCapsButton(
            label: 'Thử lại',
            expand: true,
            leading: Icons.refresh_rounded,
            onPressed: controller.start,
          ),
          ...fallbacks,
        ],
      ),
    };
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (status == PalmCameraStatus.starting)
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: HeritageColors.ritualGoldSoft,
                ),
              )
            else
              Icon(icon, size: 34, color: HeritageColors.ritualGoldSoft),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 11.5,
                color: HeritageColors.ritualText,
                height: 1.5,
              ),
            ),
            for (final action in actions) ...[
              const SizedBox(height: 10),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
