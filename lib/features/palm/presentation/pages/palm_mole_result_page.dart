import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_confirm_sheet.dart';
import '../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../domain/palm_error.dart';
import '../../domain/palm_mole.dart';
import '../../state/palm_mole_state.dart';
import '../palm_confirm.dart';
import '../providers/palm_mole_provider.dart';
import '../providers/palm_result_provider.dart';
import '../widgets/mole/palm_mole_item_card.dart';
import '../widgets/mole/palm_mole_thumb.dart';
import '../widgets/result/palm_section_card.dart';
import '../widgets/unlock/palm_unlock_sheet.dart';

/// Kết quả luận giải nốt ruồi.
class PalmMoleResultPage extends ConsumerWidget {
  const PalmMoleResultPage({required this.scanId, super.key});

  final String scanId;

  void _back(BuildContext context) => context.canPop()
      ? context.pop()
      : context.go(AppRoute.palmMolesOf(scanId));

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final ok = await showPalmConfirm(
      context,
      const HeritageConfirmSheet(
        title: 'Xóa kết quả nốt ruồi?',
        message:
            'Các nốt đã chấm và luận giải nốt ruồi của lần quét này sẽ bị '
            'xóa. 16 hồi luận giải vẫn giữ nguyên.',
        confirmLabel: 'Xóa',
        tone: HeritageConfirmTone.danger,
      ),
    );
    if (!ok || !context.mounted) return;
    final done = await ref.read(palmMoleProvider(scanId).notifier).clear();
    if (!context.mounted) return;
    if (done) {
      _back(context);
    } else {
      showHeritageSnack(
        context,
        ref.read(palmMoleProvider(scanId)).message ??
            PalmException.of(PalmErrorKind.unknown).message,
      );
    }
  }

  /// Mở khóa xong thì hỏi lại máy chủ để nhận phần luận giải đã mở.
  Future<void> _unlock(BuildContext context, WidgetRef ref) async {
    final ok = await showPalmUnlockSheet(context, scanId);
    if (!ok || !context.mounted) return;
    final fresh = await ref.read(palmMoleProvider(scanId).notifier).analyze();
    if (!context.mounted) return;
    showHeritageSnack(
      context,
      fresh
          ? 'Đã mở khóa luận giải nốt ruồi.'
          : 'Đã mở khóa. Bấm "Phân tích lại" để tải đủ luận giải.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = palmMoleProvider(scanId);
    final analysis = ref.watch(provider.select((s) => s.analysis));
    final analyzing = ref.watch(provider.select((s) => s.isAnalyzing));
    // Phân tích lại từ trang này kết thúc ở trạng thái `done`: đưa về như cũ.
    ref.listen(provider.select((s) => s.phase), (_, phase) {
      if (phase == PalmMolePhase.done) {
        ref.read(provider.notifier).acknowledgeDone();
      }
    });
    return HeritageScaffold(
      title: 'Nốt Ruồi Bàn Tay',
      onBack: () => _back(context),
      body: analysis == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Chưa có kết quả nốt ruồi.',
                      style: HeritageText.sans(
                        size: 13,
                        color: HeritageColors.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    HeritageCapsButton(
                      label: 'Chấm nốt ruồi',
                      onPressed: () => _back(context),
                    ),
                  ],
                ),
              ),
            )
          : _Content(
              scanId: scanId,
              analysis: analysis,
              analyzing: analyzing,
              onRedo: () => _back(context),
              onClear: () => _clear(context, ref),
              onUnlock: () => _unlock(context, ref),
            ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({
    required this.scanId,
    required this.analysis,
    required this.analyzing,
    required this.onRedo,
    required this.onClear,
    required this.onUnlock,
  });

  final String scanId;
  final PalmMoleAnalysis analysis;
  final bool analyzing;
  final VoidCallback onRedo;
  final VoidCallback onClear;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(
      palmResultProvider(scanId).select((r) => r.asData?.value.roiImageUrl),
    );
    final hand = analysis.handSide;
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
      children: [
        HeritageDarkPanel(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 124,
                    child: PalmMoleThumb(
                      url: url,
                      items: analysis.items,
                      onReload: () => ref
                          .read(palmResultProvider(scanId).notifier)
                          .reload(),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${analysis.items.length} NỐT RUỒI'
                          '${hand == null ? '' : ' · ${hand.label.toUpperCase()}'}',
                          style: HeritageText.sans(
                            size: 10.5,
                            weight: 700,
                            color: HeritageColors.ritualGold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tổng quan',
                          style: HeritageText.serif(
                            size: 15,
                            color: HeritageColors.ritualTitle,
                          ),
                        ),
                        if (analysis.overall.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            analysis.overall,
                            maxLines: 7,
                            overflow: TextOverflow.ellipsis,
                            style: HeritageText.sans(
                              size: 11.5,
                              height: 1.5,
                              color: HeritageColors.ritualText,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  HeritageCapsButton(
                    label: 'Chấm lại',
                    size: HeritageCapsSize.pill,
                    fontSize: 10.5,
                    horizontalPadding: 14,
                    tone: HeritageTone.obsidian,
                    onPressed: analyzing ? null : onRedo,
                  ),
                  HeritageCapsButton(
                    label: 'Xóa kết quả',
                    size: HeritageCapsSize.pill,
                    fontSize: 10.5,
                    horizontalPadding: 14,
                    tone: HeritageTone.obsidian,
                    onPressed: analyzing ? null : onClear,
                  ),
                ],
              ),
              if (analyzing) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(
                  color: HeritageColors.ritualGold,
                  backgroundColor: Color(0x33F0D388),
                ),
              ],
            ],
          ),
        ),
        if (analysis.narrative.isNotEmpty)
          PalmSection(
            title: 'Nhận định chung',
            child: PalmItemCard(
              child: Text(
                analysis.narrative,
                style: HeritageText.reading(
                  size: 15,
                  color: HeritageColors.ink,
                ),
              ),
            ),
          ),
        const SizedBox(height: 16),
        for (var i = 0; i < analysis.items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: PalmMoleItemCard(number: i + 1, item: analysis.items[i]),
          ),
        if (analysis.hasLocked)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: HeritageCapsButton(
              label: 'MỞ KHÓA TRỌN BỘ',
              leading: Icons.lock_open_rounded,
              expand: true,
              onPressed: analyzing ? null : onUnlock,
            ),
          ),
        const SizedBox(height: 10),
        Text(
          analysis.disclaimer.isEmpty
              ? 'Luận giải theo nhân tướng học, chỉ mang tính tham khảo. Nếu '
                    'nốt ruồi thay đổi hình dạng, màu sắc hoặc kích thước, '
                    'hãy đi khám bác sĩ da liễu.'
              : analysis.disclaimer,
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 10.5,
            height: 1.5,
            color: HeritageColors.inkMuted,
          ),
        ),
      ],
    );
  }
}
