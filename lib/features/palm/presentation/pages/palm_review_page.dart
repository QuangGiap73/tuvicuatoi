import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../data/palm_photo_picker.dart';
import '../providers/palm_draft_provider.dart';
import '../providers/palm_photo_info_provider.dart';
import '../widgets/ritual/palm_photo_frame.dart';
import '../widgets/ritual/palm_ritual_chip.dart';
import '../widgets/ritual/palm_tip_strip.dart';
import '../widgets/ritual/palm_ritual_page.dart';

/// TC-03 — Xem lại ảnh trước khi gửi (Phòng Nghi Lễ). Chỉ hiện thông tin thật
/// của ảnh: máy chủ mới là nơi đánh giá độ nét, nên không có nhãn "Rõ nét" giả.
class PalmReviewPage extends ConsumerStatefulWidget {
  const PalmReviewPage({super.key});

  @override
  ConsumerState<PalmReviewPage> createState() => _PalmReviewPageState();
}

class _PalmReviewPageState extends ConsumerState<PalmReviewPage> {
  @override
  void initState() {
    super.initState();
    // Mở thẳng màn này khi chưa có ảnh (khôi phục ứng dụng): về màn khởi động.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(palmDraftProvider).photoPath == null) {
        context.go(AppRoute.palm);
      }
    });
  }

  void _retake() {
    final draft = ref.read(palmDraftProvider);
    final fromCamera = draft.source == PalmPhotoSource.camera && draft.ownsFile;
    ref.read(palmDraftProvider.notifier).discard();
    if (fromCamera) {
      // Ảnh chụp trong app: "Chụp lại" quay về camera, không phải màn đầu.
      context.pushReplacement(AppRoute.palmCamera);
    } else {
      context.canPop() ? context.pop() : context.go(AppRoute.palm);
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = ref.watch(palmDraftProvider.select((s) => s.photoPath));
    return PalmRitualPage(
      title: 'Xem Lại Ảnh Bàn Tay',
      onBack: _retake,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                'Kiểm tra các đường vân Tam Tài đã rõ nét trước khi gửi vào '
                'lõi giải mã U-Net. Chụm hai ngón để phóng to.',
                textAlign: TextAlign.center,
                style: HeritageText.sans(
                  size: 11.5,
                  color: HeritageColors.ritualText,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: PalmPhotoFrame(
                path: path,
                caption: 'BẢN GHI SINH TRẮC',
                zoomable: true,
                footer: path == null ? null : _InfoChip(path: path),
              ),
            ),
            const SizedBox(height: 14),
            const PalmTipStrip(['Đủ ánh sáng', 'Không chói', 'Mã hóa NĐ13']),
            const SizedBox(height: 16),
            _Actions(
              onRetake: _retake,
              onAnalyze: path == null
                  ? null
                  : () => context.push(AppRoute.palmScan),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hai nút cuối màn. Màn hẹp (dưới 340dp) xếp dọc, nút chính nằm trên: ghép
/// ngang thì chữ "Phân tích ngay" bị cắt.
class _Actions extends StatelessWidget {
  const _Actions({required this.onRetake, required this.onAnalyze});

  final VoidCallback onRetake;
  final VoidCallback? onAnalyze;

  @override
  Widget build(BuildContext context) {
    final retake = HeritageCapsButton(
      label: 'Chụp lại',
      expand: true,
      tone: HeritageTone.obsidian,
      onPressed: onRetake,
    );
    final analyze = HeritageCapsButton(
      label: 'Phân tích ngay →',
      expand: true,
      fontSize: 12,
      onPressed: onAnalyze,
    );
    if (MediaQuery.sizeOf(context).width < 340) {
      return Column(children: [analyze, const SizedBox(height: 10), retake]);
    }
    return Row(
      children: [
        Expanded(child: retake),
        const SizedBox(width: 10),
        Expanded(child: analyze),
      ],
    );
  }
}

/// Kích thước ảnh thật; ảnh quá nhỏ thì nhắc chụp gần hơn.
class _InfoChip extends ConsumerWidget {
  const _InfoChip({required this.path});

  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(palmPhotoInfoProvider(path)).asData?.value;
    if (info == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PalmRitualChip(
        info.isSmall
            ? '${info.label} · Ảnh hơi nhỏ, nên chụp gần hơn'
            : info.label,
        icon: info.isSmall ? Icons.info_outline_rounded : Icons.check_rounded,
        color: info.isSmall
            ? HeritageColors.ritualDanger
            : HeritageColors.ritualGoldSoft,
      ),
    );
  }
}
