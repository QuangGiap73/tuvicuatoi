import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/theme/heritage_tokens.dart';
import '../../../core/widgets/heritage/heritage_background.dart';
import '../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../core/widgets/heritage/heritage_snack.dart';
import 'providers/avatar_frame_providers.dart';
import 'widgets/avatar_frame_grid.dart';
import 'widgets/avatar_preview_stage.dart';

/// SH-06 Avatar Hoàng Gia: đổi ảnh, xem thử và áp dụng khung.
///
/// Khung mặc định luôn dùng được; các khung VIP chỉ áp dụng khi máy chủ đã mở
/// khoá (`hasUnlockedAvatarFrames`), nếu chưa thì vẫn xem thử được và nút cuối
/// dẫn tới trang gói.
class AvatarFramePage extends ConsumerWidget {
  const AvatarFramePage({super.key});

  void _leave(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoute.wallet);

  @override
  Widget build(BuildContext context, WidgetRef ref) => HeritageScaffold(
    title: 'Avatar Hoàng Gia',
    onBack: () {
      if (!ref.read(avatarFrameControllerProvider).isSaving) _leave(context);
    },
    trailing: const _SyncPill(),
    body: HeritageScrollBody(
      child: Column(
        children: [
          const AvatarPreviewStage(),
          const SizedBox(height: 18),
          const HeritageSectionTitle('BỘ SƯU TẬP KHUNG HOÀNG GIA'),
          const SizedBox(height: 14),
          const AvatarFrameGrid(),
          const SizedBox(height: 18),
          _ApplyArea(onDone: () => _leave(context)),
        ],
      ),
    ),
  );
}

/// "Đã đồng bộ" khi khung xem thử trùng khung đã lưu, ngược lại "Chưa áp dụng".
class _SyncPill extends ConsumerWidget {
  const _SyncPill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preview = ref.watch(
      avatarFrameControllerProvider.select((s) => s.preview),
    );
    final synced = preview == ref.watch(currentAvatarFrameProvider);
    return HeritageCapsButton(
      label: synced ? 'Đã đồng bộ' : 'Chưa áp dụng',
      tone: HeritageTone.crimson,
      size: HeritageCapsSize.pill,
      decorative: true,
      onPressed: null,
    );
  }
}

class _ApplyArea extends ConsumerWidget {
  const _ApplyArea({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (preview, saving, error) = ref.watch(
      avatarFrameControllerProvider.select(
        (s) => (s.preview, s.isSaving, s.errorMessage),
      ),
    );
    final saved = ref.watch(currentAvatarFrameProvider);
    final unlockedAll = ref.watch(avatarFramesUnlockedProvider);
    final locked = !preview.isUnlocked(unlockedAll: unlockedAll);

    final label = saving
        ? 'Đang áp dụng…'
        : locked
        ? 'Mở Khóa Bộ Khung VIP'
        : preview == saved
        ? 'Đang Đeo Khung "${preview.title}"'
        : 'Áp Dụng Khung "${preview.title}"';

    Future<void> onPressed() async {
      if (locked) {
        context.push(AppRoute.coinPackages);
        return;
      }
      final ok = await ref.read(avatarFrameControllerProvider.notifier).apply();
      if (!context.mounted || !ok) return;
      showHeritageSnack(context, 'Đã áp dụng khung "${preview.title}".');
      onDone();
    }

    return Column(
      children: [
        if (error != null) ...[
          Text(
            error,
            textAlign: TextAlign.center,
            style: HeritageText.sans(size: 12, color: HeritageColors.crimson),
          ),
          const SizedBox(height: 10),
        ],
        HeritageCapsButton(
          label: label,
          expand: true,
          leading: locked
              ? Icons.lock_outline_rounded
              : Icons.workspace_premium,
          onPressed: saving || (!locked && preview == saved) ? null : onPressed,
        ),
      ],
    );
  }
}
