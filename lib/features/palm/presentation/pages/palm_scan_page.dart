import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_confirm_sheet.dart';
import '../../state/palm_flow_state.dart';
import '../palm_confirm.dart';
import '../providers/palm_draft_provider.dart';
import '../providers/palm_scan_flow_provider.dart';
import '../widgets/ritual/palm_photo_frame.dart';
import '../widgets/ritual/palm_retry_button.dart';
import '../widgets/ritual/palm_ritual_chip.dart';
import '../widgets/ritual/palm_ritual_page.dart';
import '../widgets/ritual/palm_scan_sweep.dart';
import '../widgets/ritual/palm_step_row.dart';

/// TC-04 — Nghi lễ quét: tải ảnh, tách 4 đường, luận 16 hồi. Tiến trình hiện
/// theo đúng lời gọi máy chủ và thời gian thật của từng bước.
class PalmScanPage extends ConsumerStatefulWidget {
  const PalmScanPage({super.key});

  @override
  ConsumerState<PalmScanPage> createState() => _PalmScanPageState();
}

class _PalmScanPageState extends ConsumerState<PalmScanPage> {
  late final PalmScanFlow _flow = ref.read(palmScanFlowProvider.notifier);
  late final PalmDraft _draft;

  /// Hẹn giờ tự mở kết quả; huỷ khi rời màn để không chạy mồ côi.
  Timer? _autoOpen;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(palmDraftProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(palmDraftProvider).photoPath == null) {
        context.go(AppRoute.palm);
        return;
      }
      _flow.start();
    });
  }

  @override
  void dispose() {
    _autoOpen?.cancel();
    // Thoát bằng đường khác (đổi tab, mở liên kết): không để máy chủ chạy tiếp.
    Future.microtask(_flow.cancel);
    super.dispose();
  }

  Future<void> _leave() async {
    if (ref.read(palmScanFlowProvider).running) {
      final stop = await _confirmStop();
      if (!stop || !mounted) return;
      _flow.cancel();
    } else if (ref.read(palmScanFlowProvider).done) {
      // Đã quét xong rồi mới bấm thoát: ảnh đã lên máy chủ, không giữ trên máy.
      _draft.discard();
    }
    if (mounted) context.canPop() ? context.pop() : context.go(AppRoute.palm);
  }

  Future<bool> _confirmStop() => showPalmConfirm(
    context,
    const HeritageConfirmSheet(
      title: 'Dừng giải mã?',
      message:
          'Quá trình đang chạy sẽ bị hủy. Bạn có thể quay lại bước xem ảnh và '
          'phân tích lại sau.',
      confirmLabel: 'Dừng lại',
      cancelLabel: 'Tiếp tục',
    ),
  );

  /// Mở màn kết quả, thay màn quét: quay lại sẽ về trang Tuệ Chỉ.
  void _openResult() {
    final scanId = ref.read(palmScanFlowProvider).result?.scanId;
    if (scanId == null || !mounted) return;
    context.pushReplacement(AppRoute.palmResultOf(scanId));
    // Ảnh đã nằm trên máy chủ và trong Kho Lưu Trữ: xoá bản sao trên máy. Chờ
    // màn kết quả lấy xong dữ liệu và màn chuyển cảnh kết thúc rồi mới dọn.
    final draft = _draft;
    Future<void>.delayed(const Duration(milliseconds: 800), draft.discard);
  }

  void _pickAnother() {
    ref.read(palmDraftProvider.notifier).discard();
    context.go(AppRoute.palm);
  }

  @override
  Widget build(BuildContext context) {
    final running = ref.watch(palmScanFlowProvider.select((s) => s.running));
    // Quét xong: dừng một nhịp cho người dùng thấy "Hoàn tất" rồi tự sang kết quả.
    ref.listen(palmScanFlowProvider.select((s) => s.done), (_, done) {
      if (!done) return;
      _autoOpen?.cancel();
      _autoOpen = Timer(const Duration(milliseconds: 900), () {
        if (mounted && ref.read(palmScanFlowProvider).done) _openResult();
      });
    });
    return PopScope(
      canPop: !running,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: PalmRitualPage(
        title: 'Nghi Lễ Quét U-Net',
        onBack: _leave,
        trailing: const _PhasePill(),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Heading(),
              const SizedBox(height: 12),
              const Expanded(child: _Stage()),
              const SizedBox(height: 14),
              const _Steps(),
              const SizedBox(height: 14),
              _Actions(
                onRetry: _flow.retry,
                onLeave: _leave,
                onPickAnother: _pickAnother,
                onOpenResult: _openResult,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        'AI NHÂN TƯỚNG HỌC ĐANG GIẢI MÃ',
        textAlign: TextAlign.center,
        style: HeritageText.sans(
          size: 9.5,
          weight: 700,
          color: HeritageColors.ritualGold,
          letterSpacing: 2,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'Soi Sáng 4 Mạch Đường Tam Tài',
        textAlign: TextAlign.center,
        style: HeritageText.serif(size: 15, color: const Color(0xFFFFF5E2)),
      ),
    ],
  );
}

class _PhasePill extends ConsumerWidget {
  const _PhasePill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = ref.watch(
      palmScanFlowProvider.select(
        (s) => switch (s.phase) {
          PalmFlowPhase.done => 'Hoàn tất',
          PalmFlowPhase.failed => 'Gặp lỗi',
          _ => 'Bước ${s.step.index + 1}/${PalmStep.values.length}',
        },
      ),
    );
    return HeritageCapsButton(
      label: label,
      tone: HeritageTone.obsidian,
      size: HeritageCapsSize.pill,
      fontSize: 10.5,
      horizontalPadding: 16,
      decorative: true,
      onPressed: null,
    );
  }
}

/// Khung ảnh có tia quét; ảnh lấy từ bản nháp, chỉ dựng lại khi trạng thái
/// chạy/tay nhận ra đổi.
class _Stage extends ConsumerWidget {
  const _Stage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = ref.watch(palmDraftProvider.select((s) => s.photoPath));
    final (running, step, result) = ref.watch(
      palmScanFlowProvider.select((s) => (s.running, s.step, s.result)),
    );
    final caption = result == null
        ? 'BẢN GHI SINH TRẮC'
        : '${result.hand.label.toUpperCase()} · ${result.handNature.toUpperCase()}';
    return PalmPhotoFrame(
      path: path,
      caption: caption,
      overlay: PalmScanSweep(active: running),
      footer: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: PalmRitualChip(
          running
              ? switch (step) {
                  PalmStep.upload => 'Đang tải ảnh lên máy chủ',
                  PalmStep.analyze => 'Đang tách 4 đường Tam Tài',
                  PalmStep.interpret => 'Đang luận giải 16 hồi',
                }
              : result != null
              ? 'Đã giải mã xong'
              : 'Giải mã chưa hoàn tất',
        ),
      ),
    );
  }
}

class _Steps extends ConsumerWidget {
  const _Steps();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(palmScanFlowProvider);
    return Column(
      children: [
        for (final step in PalmStep.values) ...[
          PalmStepRow(
            index: step.index + 1,
            title: step.title,
            status: _statusOf(state, step),
            took: state.took[step],
            runningLabel: step == PalmStep.interpret
                ? 'Đang luận'
                : 'Đang chạy',
          ),
          if (step != PalmStep.values.last) const SizedBox(height: 8),
        ],
        if (state.failed && state.error != null) ...[
          const SizedBox(height: 10),
          Text(
            state.error!.message,
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 11,
              color: HeritageColors.ritualDanger,
              height: 1.45,
            ),
          ),
        ],
      ],
    );
  }

  static PalmStepStatus _statusOf(PalmFlowState state, PalmStep step) {
    if (state.took.containsKey(step)) return PalmStepStatus.done;
    if (state.step == step) {
      return switch (state.phase) {
        PalmFlowPhase.running => PalmStepStatus.running,
        PalmFlowPhase.failed => PalmStepStatus.failed,
        _ => PalmStepStatus.pending,
      };
    }
    return PalmStepStatus.pending;
  }
}

class _Actions extends ConsumerWidget {
  const _Actions({
    required this.onRetry,
    required this.onLeave,
    required this.onPickAnother,
    required this.onOpenResult,
  });

  final VoidCallback onRetry;
  final VoidCallback onLeave;
  final VoidCallback onPickAnother;
  final VoidCallback onOpenResult;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(palmScanFlowProvider);
    final error = state.error;
    if (state.done) {
      return HeritageCapsButton(
        label: 'Xem Bản Đồ 16 Hồi →',
        expand: true,
        onPressed: onOpenResult,
      );
    }
    if (state.failed && error != null) {
      if (error.needsNewPhoto) {
        return HeritageCapsButton(
          label: 'Chọn ảnh khác',
          expand: true,
          leading: Icons.photo_camera_outlined,
          onPressed: onPickAnother,
        );
      }
      return Row(
        children: [
          if (error.canRetry) ...[
            Expanded(
              child: PalmRetryButton(
                // Làm mới bộ đếm mỗi lần lỗi mới.
                key: ObjectKey(error),
                wait: error.retryAfter,
                onPressed: onRetry,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: HeritageCapsButton(
              label: 'Quay lại',
              expand: true,
              tone: HeritageTone.obsidian,
              onPressed: onLeave,
            ),
          ),
        ],
      );
    }
    return const HeritageCapsButton(
      label: 'Đang giải mã…',
      expand: true,
      onPressed: null,
    );
  }
}
