import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../data/palm_photo_picker.dart';
import '../providers/palm_camera_provider.dart';
import '../providers/palm_draft_provider.dart';
import '../widgets/ritual/palm_camera_controls.dart';
import '../widgets/ritual/palm_camera_viewfinder.dart';
import '../widgets/ritual/palm_ritual_chip.dart';
import '../widgets/ritual/palm_ritual_page.dart';

/// TC-02 — Camera chụp bàn tay ngay trong app (Phòng Nghi Lễ).
///
/// Camera chỉ mở khi màn đang hiện và đóng khi ẩn app / để yên lâu: xem
/// [PalmCameraController].
class PalmCameraPage extends ConsumerStatefulWidget {
  const PalmCameraPage({super.key});

  @override
  ConsumerState<PalmCameraPage> createState() => _PalmCameraPageState();
}

class _PalmCameraPageState extends ConsumerState<PalmCameraPage>
    with WidgetsBindingObserver {
  late final PalmCameraController _camera = ref.read(
    palmCameraProvider.notifier,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _camera.start();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _camera.resume();
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        _camera.pause();
    }
  }

  void _leave() => context.canPop() ? context.pop() : context.go(AppRoute.palm);

  Future<void> _shoot() async {
    final path = await _camera.shoot();
    if (!mounted) return;
    if (path == null) {
      // Huỷ hoặc lỗi: lỗi đã hiện trên khung ngắm.
      return;
    }
    final result = await ref
        .read(palmDraftProvider.notifier)
        .useCapturedPhoto(path);
    if (mounted) _handle(result);
  }

  Future<void> _fallback(PalmPhotoSource source) async {
    final result = await ref.read(palmDraftProvider.notifier).pick(source);
    if (mounted) _handle(result);
  }

  void _handle(PalmPickResult result) {
    switch (result) {
      case PalmPicked():
        // Thay màn camera bằng màn xem lại: camera được đóng hẳn.
        context.pushReplacement(AppRoute.palmReview);
      case PalmPickFailed(:final error):
        showHeritageSnack(context, error.message);
      case PalmPickCancelled():
        break;
    }
  }

  @override
  Widget build(BuildContext context) => PalmRitualPage(
    title: 'Camera AR Soi Bàn Tay',
    onBack: _leave,
    trailing: const PalmTorchPill(),
    body: Listener(
      // Mọi chạm kéo dài thời gian chờ trước khi tự đóng camera.
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _camera.touch(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Expanded(child: PalmRitualChip('Đủ sáng')),
                SizedBox(width: 8),
                Expanded(child: PalmRitualChip('Mở rộng tay')),
                SizedBox(width: 8),
                Expanded(child: PalmRitualChip('Giữ chắc máy')),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: PalmCameraViewfinder(
                onGallery: () => _fallback(PalmPhotoSource.gallery),
                onSystemCamera: () => _fallback(PalmPhotoSource.camera),
              ),
            ),
            const SizedBox(height: 10),
            const PalmGuideLegend(),
            const SizedBox(height: 12),
            PalmCameraControls(onShoot: _shoot),
          ],
        ),
      ),
    ),
  );
}
