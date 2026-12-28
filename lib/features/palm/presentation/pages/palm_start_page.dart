import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../data/palm_photo_picker.dart';
import '../palm_viewer_picker.dart';
import '../providers/palm_consent_provider.dart';
import '../providers/palm_draft_provider.dart';
import '../providers/palm_viewer_providers.dart';
import '../widgets/palm_consent_card.dart';
import '../widgets/palm_intro_banner.dart';
import '../widgets/palm_start_tips.dart';
import '../widgets/palm_viewer_card.dart';

/// TC-01 — Khởi động quét chỉ tay. Máy chủ tự nhận ra tay trái hay tay phải
/// từ ảnh nên màn này không hỏi tay nào.
class PalmStartPage extends ConsumerWidget {
  const PalmStartPage({super.key});

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoute.home);

  Future<void> _start(
    BuildContext context,
    WidgetRef ref,
    PalmPhotoSource source,
  ) async {
    // Chụp: mở camera ngay trong app. Thư viện: bộ chọn ảnh của hệ thống.
    if (source == PalmPhotoSource.camera) {
      context.push(AppRoute.palmCamera);
      return;
    }
    final result = await ref.read(palmDraftProvider.notifier).pick(source);
    if (!context.mounted) return;
    switch (result) {
      case PalmPicked():
        context.push(AppRoute.palmReview);
      case PalmPickCancelled():
        break;
      case PalmPickFailed(:final error):
        showHeritageSnack(context, error.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => HeritageScaffold(
    title: 'Tuệ Chỉ AI',
    onBack: () => _back(context),
    trailingReserve: 124,
    trailing: HeritageCapsButton(
      label: 'Kết quả cũ',
      tone: HeritageTone.gold,
      size: HeritageCapsSize.pill,
      fontSize: 10.5,
      horizontalPadding: 12,
      onPressed: () => context.push(AppRoute.palmHistory),
    ),
    body: HeritageScrollBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PalmIntroBanner(),
          const SizedBox(height: 14),
          PalmViewerCard(
            onChange: () => pickPalmViewer(context, ref),
            onCompleteProfile: () => context.push(AppRoute.personalProfile),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
            child: Text(
              'Hệ thống tự nhận diện tay trái hoặc tay phải từ ảnh.',
              style: HeritageText.sans(
                size: 12,
                color: HeritageColors.inkLabel,
              ),
            ),
          ),
          const PalmConsentCard(),
          const SizedBox(height: 16),
          _Actions(onPick: (source) => _start(context, ref, source)),
          const PalmStartTips(),
        ],
      ),
    ),
  );
}

class _Actions extends ConsumerWidget {
  const _Actions({required this.onPick});

  final void Function(PalmPhotoSource source) onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consent = ref.watch(palmConsentProvider.select((s) => s.accepted));
    final ready = ref.watch(
      palmViewerProvider.select((v) => v?.isReady ?? false),
    );
    final picking = ref.watch(palmDraftProvider.select((s) => s.picking));
    final enabled = consent && ready && !picking;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeritageCapsButton(
          label: 'Mở Camera Quét Bàn Tay',
          expand: true,
          leading: Icons.photo_camera_outlined,
          onPressed: enabled ? () => onPick(PalmPhotoSource.camera) : null,
        ),
        const SizedBox(height: 10),
        HeritageCapsButton(
          label: 'Chọn Ảnh Từ Thư Viện',
          expand: true,
          tone: HeritageTone.gold,
          leading: Icons.attach_file_rounded,
          onPressed: enabled ? () => onPick(PalmPhotoSource.gallery) : null,
        ),
        if (!consent)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              'Hãy tích vào ô cam kết bảo mật để tiếp tục.',
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 11,
                color: HeritageColors.inkMuted,
              ),
            ),
          ),
      ],
    );
  }
}
