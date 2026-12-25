import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../data/palm_camera.dart';
import '../../providers/palm_camera_provider.dart';
import 'palm_hand_guide.dart';

/// Nút đèn ở góc phải thanh tiêu đề.
class PalmTorchPill extends ConsumerWidget {
  const PalmTorchPill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (ready, back, on) = ref.watch(
      palmCameraProvider.select(
        (s) => (s.ready && !s.busy, s.lens == PalmLens.back, s.torchOn),
      ),
    );
    return HeritageCapsButton(
      label: 'Đèn',
      tone: on ? HeritageTone.gold : HeritageTone.obsidian,
      size: HeritageCapsSize.pill,
      fontSize: 10.5,
      horizontalPadding: 16,
      leading: on ? Icons.flashlight_on_rounded : Icons.flashlight_off_rounded,
      // Cam trước không có đèn pin.
      onPressed: ready && back
          ? ref.read(palmCameraProvider.notifier).toggleTorch
          : null,
    );
  }
}

/// Chú thích màu 4 đường Tam Tài của khung căn.
class PalmGuideLegend extends StatelessWidget {
  const PalmGuideLegend({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 14,
    runSpacing: 4,
    children: [
      for (final (name, color) in palmGuideLegend)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Text(
              name,
              style: HeritageText.sans(
                size: 9.5,
                color: const Color(0xFFDFCBB5),
              ),
            ),
          ],
        ),
    ],
  );
}

/// Thanh điều khiển đáy: Lật khung · Chụp · Đổi camera.
class PalmCameraControls extends ConsumerWidget {
  const PalmCameraControls({required this.onShoot, super.key});

  final VoidCallback onShoot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(palmCameraProvider);
    final controller = ref.read(palmCameraProvider.notifier);
    return HeritageFrame(
      style: HeritageFrameStyle.cardDarkTile,
      fillWidth: true,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _SideButton(
            icon: Icons.back_hand_outlined,
            label: 'Lật khung',
            onTap: state.ready && !state.busy ? controller.toggleFlip : null,
          ),
          _Shutter(
            enabled: state.ready && !state.capturing,
            counting: state.counting,
            onTap: state.counting ? controller.cancelCountdown : onShoot,
          ),
          _SideButton(
            icon: Icons.cached_rounded,
            label: state.lens.label,
            onTap: state.ready && state.canSwitchLens && !state.busy
                ? controller.switchLens
                : null,
          ),
        ],
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label,
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Opacity(
        opacity: onTap == null ? .4 : 1,
        child: SizedBox(
          width: 76,
          height: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: HeritageColors.ritualGoldSoft),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                style: HeritageText.sans(
                  size: 11,
                  weight: 600,
                  color: const Color(0xFFDFCBB5),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Shutter extends StatelessWidget {
  const _Shutter({
    required this.enabled,
    required this.counting,
    required this.onTap,
  });

  final bool enabled;
  final bool counting;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: enabled,
    label: counting ? 'Huỷ chụp' : 'Chụp ảnh',
    excludeSemantics: true,
    child: GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : .4,
        child: Container(
          width: 64,
          height: 64,
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: HeritageColors.ritualGoldSoft, width: 3),
            color: const Color(0x477D1E16),
          ),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF5DC93), Color(0xFFB8892E)],
              ),
            ),
            child: Icon(
              counting ? Icons.close_rounded : Icons.photo_camera_outlined,
              size: 20,
              color: HeritageColors.onGold,
            ),
          ),
        ),
      ),
    ),
  );
}
