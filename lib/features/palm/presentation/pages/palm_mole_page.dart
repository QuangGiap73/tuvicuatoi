import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_confirm_sheet.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../domain/palm_error.dart';
import '../../domain/palm_mole.dart';
import '../../domain/palm_result.dart';
import '../../state/palm_mole_state.dart';
import '../palm_confirm.dart';
import '../providers/palm_mole_provider.dart';
import '../providers/palm_result_provider.dart';
import '../widgets/mole/palm_mole_canvas.dart';
import '../widgets/mole/palm_mole_pin_list.dart';
import '../widgets/mole/palm_mole_pin_sheet.dart';
import '../widgets/ritual/palm_ritual_page.dart';

/// Chấm nốt ruồi trên ảnh bàn tay rồi gửi luận giải.
class PalmMolePage extends ConsumerWidget {
  const PalmMolePage({required this.scanId, super.key});

  final String scanId;

  void _exit(BuildContext context) => context.canPop()
      ? context.pop()
      : context.go(AppRoute.palmResultOf(scanId));

  /// Thoát màn: còn nốt chưa phân tích thì hỏi trước, tránh mất công chấm.
  Future<void> _back(BuildContext context, WidgetRef ref) async {
    final state = ref.read(palmMoleProvider(scanId));
    if (!_hasUnsavedPins(state)) return _exit(context);
    final leave = await showPalmConfirm(
      context,
      const HeritageConfirmSheet(
        title: 'Thoát mà chưa phân tích?',
        message:
            'Các nốt ruồi bạn vừa chấm chưa được phân tích nên sẽ mất nếu thoát '
            'bây giờ.',
        confirmLabel: 'Thoát',
        cancelLabel: 'Ở lại chấm tiếp',
        tone: HeritageConfirmTone.danger,
      ),
    );
    if (leave && context.mounted) _exit(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(palmResultProvider(scanId));
    // Có kết quả mới thì mở trang kết quả. Chỉ khi màn này đang ở trên cùng:
    // phân tích lại từ trang kết quả (sau mở khóa) không được mở thêm trang.
    ref.listen(palmMoleProvider(scanId).select((s) => s.phase), (_, phase) {
      if (phase == PalmMolePhase.done &&
          (ModalRoute.of(context)?.isCurrent ?? false)) {
        ref.read(palmMoleProvider(scanId).notifier).acknowledgeDone();
        context.push(AppRoute.palmMoleResultOf(scanId));
      }
    });
    final unsaved = ref.watch(palmMoleProvider(scanId).select(_hasUnsavedPins));
    return PopScope(
      // Vuốt/nút Back của hệ thống cũng phải hỏi như nút quay lại trên màn.
      canPop: !unsaved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back(context, ref);
      },
      child: PalmRitualPage(
        title: 'Chấm Nốt Ruồi',
        onBack: () => _back(context, ref),
        body: switch (async) {
          AsyncValue(:final value?) => _Editor(data: value),
          AsyncValue(:final error?) => _Message(
            text: error is PalmException
                ? error.message
                : PalmException.of(PalmErrorKind.unknown).message,
            action: 'Thử lại',
            onAction: () =>
                ref.read(palmResultProvider(scanId).notifier).reload(),
          ),
          _ => const Center(
            child: CircularProgressIndicator(color: HeritageColors.ritualGold),
          ),
        },
      ),
    );
  }
}

/// Có nốt đã chấm/chỉnh mà chưa được phân tích (thoát sẽ mất).
bool _hasUnsavedPins(PalmMoleState s) =>
    s.changedSinceAnalysis && s.pins.isNotEmpty && !s.isAnalyzing;

class _Editor extends ConsumerWidget {
  const _Editor({required this.data});

  final PalmResultData data;

  String get _id => data.scanId;

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final ok = await showPalmConfirm(
      context,
      const HeritageConfirmSheet(
        title: 'Xóa các nốt ruồi?',
        message:
            'Các nốt đã chấm và kết quả luận giải nốt ruồi của lần quét này '
            'sẽ bị xóa. Ảnh và 16 hồi luận giải vẫn giữ nguyên.',
        confirmLabel: 'Xóa',
        tone: HeritageConfirmTone.danger,
      ),
    );
    if (!ok || !context.mounted) return;
    final done = await ref.read(palmMoleProvider(_id).notifier).clear();
    if (!context.mounted) return;
    if (!done) {
      showHeritageSnack(
        context,
        ref.read(palmMoleProvider(_id)).message ??
            PalmException.of(PalmErrorKind.unknown).message,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = palmMoleProvider(_id);
    final state = ref.watch(
      provider.select(
        (s) => (
          s.pins,
          s.selectedId,
          s.phase,
          s.analysis != null,
          s.changedSinceAnalysis,
          s.message,
        ),
      ),
    );
    final (pins, selectedId, phase, hasAnalysis, changed, message) = state;
    final controller = ref.read(provider.notifier);
    final analyzing = phase == PalmMolePhase.analyzing;
    void edit(String id, {bool isNew = false}) {
      controller.select(id);
      showPalmMoleSheet(context, _id, id, isNew: isNew);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
      children: [
        Center(
          child: Text(
            'CHẠM ẢNH ĐỂ ĐẶT NỐT · TỐI ĐA $palmMaxMoles',
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 10.5,
              weight: 700,
              letterSpacing: .6,
              color: HeritageColors.ritualGold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            'Chạm nốt để sửa · kéo nốt để dời',
            style: HeritageText.sans(
              size: 11,
              color: HeritageColors.ritualText,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: PalmMoleCanvas(
              data: data,
              onEditPin: edit,
              onNewPin: (id) => edit(id, isNew: true),
            ),
          ),
        ),
        const SizedBox(height: 14),
        PalmMolePinList(
          pins: pins,
          selectedId: selectedId,
          onEdit: edit,
          onRemove: controller.removePin,
        ),
        if (phase == PalmMolePhase.error && message != null) ...[
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 12,
              height: 1.5,
              color: HeritageColors.ritualDanger,
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (analyzing) ...[
          const LinearProgressIndicator(
            color: HeritageColors.ritualGold,
            backgroundColor: Color(0x33F0D388),
          ),
          const SizedBox(height: 8),
          Text(
            'Đang luận giải nốt ruồi… có thể mất vài chục giây.',
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 11.5,
              color: HeritageColors.ritualText,
            ),
          ),
          const SizedBox(height: 12),
        ],
        HeritageCapsButton(
          label: hasAnalysis
              ? 'PHÂN TÍCH LẠI'
              : pins.isEmpty
              ? 'PHÂN TÍCH NỐT RUỒI'
              : 'PHÂN TÍCH ${pins.length} NỐT RUỒI',
          expand: true,
          onPressed: pins.isEmpty || analyzing ? null : controller.analyze,
        ),
        if (hasAnalysis && !changed && !analyzing) ...[
          const SizedBox(height: 10),
          HeritageCapsButton(
            label: 'XEM KẾT QUẢ ĐÃ LƯU',
            tone: HeritageTone.gold,
            expand: true,
            onPressed: () => context.push(AppRoute.palmMoleResultOf(_id)),
          ),
        ],
        if ((pins.isNotEmpty || hasAnalysis) && !analyzing) ...[
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              onPressed: () => _clear(context, ref),
              child: Text(
                'Xóa tất cả nốt đã chấm',
                style: HeritageText.sans(
                  size: 12,
                  weight: 600,
                  color: HeritageColors.ritualDanger,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.text,
    required this.action,
    required this.onAction,
  });

  final String text;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 13,
              height: 1.5,
              color: HeritageColors.ritualText,
            ),
          ),
          const SizedBox(height: 16),
          HeritageCapsButton(label: action, onPressed: onAction),
        ],
      ),
    ),
  );
}
