import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_confirm_sheet.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../domain/palm_error.dart';
import '../../domain/palm_reading.dart';
import '../../domain/palm_result.dart';
import '../palm_confirm.dart';
import '../providers/palm_draft_provider.dart';
import '../providers/palm_history_provider.dart';
import '../providers/palm_result_provider.dart';
import '../providers/palm_result_ui_provider.dart';
import '../widgets/result/palm_advices_section.dart';
import '../widgets/unlock/palm_unlock_sheet.dart';
import '../widgets/result/palm_chapter_card.dart';
import '../widgets/result/palm_essence_section.dart';
import '../widgets/result/palm_map_panel.dart';
import '../widgets/result/palm_mounts_section.dart';
import '../widgets/result/palm_phases_section.dart';
import '../widgets/result/palm_tam_tai_section.dart';
import '../widgets/result/palm_theme_tabs.dart';

/// TC-05 — Kết quả Tuệ Chỉ: bản đồ 4 đường + luận giải 4 chủ đề × 4 hồi.
class PalmResultPage extends ConsumerStatefulWidget {
  const PalmResultPage({required this.scanId, super.key});

  final String scanId;

  @override
  ConsumerState<PalmResultPage> createState() => _PalmResultPageState();
}

class _PalmResultPageState extends ConsumerState<PalmResultPage> {
  bool _deleting = false;

  void _back() => context.canPop() ? context.pop() : context.go(AppRoute.palm);

  Future<void> _unlock() async {
    final ok = await showPalmUnlockSheet(context, widget.scanId);
    if (ok && mounted) {
      showHeritageSnack(context, 'Đã mở khóa trọn bộ 16 hồi.');
    }
  }

  Future<void> _delete() async {
    if (_deleting) return;
    final ok = await showPalmConfirm(
      context,
      const HeritageConfirmSheet(
        title: 'Xóa ảnh và kết quả?',
        eyebrow: 'QUYỀN XÓA THEO NĐ13',
        tone: HeritageConfirmTone.danger,
        message:
            'Ảnh bàn tay là dữ liệu sinh trắc học. Bạn có quyền xóa vĩnh viễn '
            'bất cứ lúc nào.',
        warningTitle: 'Không thể hoàn tác',
        bullets: [
          'Ảnh bàn tay bị xóa khỏi máy chủ.',
          'Bài luận giải 16 hồi của lần quét này cũng bị xóa.',
        ],
        confirmLabel: 'Xóa vĩnh viễn',
        cancelLabel: 'Giữ lại',
      ),
    );
    if (!ok || !mounted) return;
    setState(() => _deleting = true);
    try {
      await ref.read(palmResultProvider(widget.scanId).notifier).delete();
      if (!mounted) return;
      ref.read(palmDraftProvider.notifier).discard();
      ref.read(palmHistoryProvider.notifier).removeLocal(widget.scanId);
      showHeritageSnack(context, 'Đã xóa ảnh và kết quả của lần quét này.');
      context.go(AppRoute.palm);
    } on PalmException catch (error) {
      if (!mounted) return;
      setState(() => _deleting = false);
      showHeritageSnack(context, error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(palmResultProvider(widget.scanId));
    return HeritageScaffold(
      title: 'Kết Quả Tuệ Chỉ (16 Hồi)',
      onBack: _back,
      trailingReserve: 124,
      trailing: HeritageCapsButton(
        label: 'PDF / Thẻ',
        tone: HeritageTone.gold,
        size: HeritageCapsSize.pill,
        fontSize: 10.5,
        horizontalPadding: 12,
        onPressed: () => showComingSoon(context, 'Xuất PDF / Thẻ'),
      ),
      body: Stack(
        children: [
          switch (async) {
            AsyncValue(:final value?) => _Content(
              data: value,
              onDelete: _delete,
              onUnlock: _unlock,
            ),
            AsyncValue(:final error?) => _ErrorView(
              error: error,
              onRetry: () =>
                  ref.read(palmResultProvider(widget.scanId).notifier).reload(),
              onBack: _back,
            ),
            _ => const Center(
              child: CircularProgressIndicator(color: HeritageColors.crimson),
            ),
          },
          if (_deleting)
            const Positioned.fill(
              child: AbsorbPointer(
                child: ColoredBox(
                  color: Color(0x44000000),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: LinearProgressIndicator(
                      color: HeritageColors.crimson,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({
    required this.data,
    required this.onDelete,
    required this.onUnlock,
  });

  final PalmResultData data;
  final VoidCallback onDelete;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reading = data.reading;
    final selected = ref.watch(palmResultUiProvider.select((s) => s.theme));
    final theme = reading.themes.isEmpty
        ? null
        : reading.themes.firstWhere(
            (t) => t.code == selected,
            orElse: () => reading.themes.first,
          );
    return CustomScrollView(
      // Danh sách dài: chỉ dựng các khối đang gần màn hình.
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
          sliver: SliverToBoxAdapter(child: PalmMapPanel(data: data)),
        ),
        if (reading.missingBirthNote != null &&
            reading.missingBirthNote!.isNotEmpty)
          SliverToBoxAdapter(child: _BirthNote(reading.missingBirthNote!)),
        if (theme != null) ...[
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: HeritageCapsButton(
                      label: 'NGHE AI',
                      tone: HeritageTone.gold,
                      expand: true,
                      leading: Icons.headphones_rounded,
                      onPressed: () =>
                          context.push(AppRoute.palmAudioOf(data.scanId)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: HeritageCapsButton(
                      label: 'NỐT RUỒI',
                      tone: HeritageTone.gold,
                      expand: true,
                      leading: Icons.touch_app_rounded,
                      onPressed: () =>
                          context.push(AppRoute.palmMolesOf(data.scanId)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          SliverToBoxAdapter(child: PalmThemeTabs(themes: reading.themes)),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            sliver: SliverToBoxAdapter(
              child: RepaintBoundary(
                child: PalmChapterCard(
                  theme: theme,
                  unlockedFull: reading.isUnlockedFull,
                  onDelete: onDelete,
                  onUnlock: onUnlock,
                ),
              ),
            ),
          ),
          if (theme.keyTakeaway.isNotEmpty)
            SliverToBoxAdapter(child: _Takeaway(theme: theme)),
        ],
        SliverList.list(
          children: [
            if (reading.essenceCards.isNotEmpty)
              PalmEssenceSection(cards: reading.essenceCards),
            if (data.analysis.tamTai.pillars.isNotEmpty)
              PalmTamTaiSection(
                tamTai: data.analysis.tamTai,
                notes: reading.tamTaiNotes,
              ),
            if (reading.mounts.isNotEmpty)
              PalmMountsSection(mounts: reading.mounts),
            if (reading.phases.isNotEmpty)
              PalmPhasesSection(phases: reading.phases),
            if (reading.advices.isNotEmpty || reading.moralQuote.isNotEmpty)
              PalmAdvicesSection(
                advices: reading.advices,
                quote: reading.moralQuote,
              ),
            const SizedBox(height: 40),
          ],
        ),
      ],
    );
  }
}

class _BirthNote extends StatelessWidget {
  const _BirthNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.info_outline_rounded,
          size: 16,
          color: HeritageColors.bronze,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: HeritageText.sans(
              size: 11,
              color: HeritageColors.inkLabel,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Điểm cốt lõi của chủ đề đang xem.
class _Takeaway extends StatelessWidget {
  const _Takeaway({required this.theme});

  final PalmTheme theme;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(26, 14, 26, 0),
    child: Text.rich(
      TextSpan(
        style: HeritageText.sans(
          size: 12,
          color: HeritageColors.inkLabel,
          height: 1.55,
        ),
        children: [
          TextSpan(
            text: 'Điểm cốt lõi: ',
            style: HeritageText.sans(
              size: 12,
              weight: 700,
              color: HeritageColors.crimson,
            ),
          ),
          TextSpan(text: theme.keyTakeaway),
        ],
      ),
    ),
  );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.error,
    required this.onRetry,
    required this.onBack,
  });

  final Object error;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final message = error is PalmException
        ? (error as PalmException).message
        : PalmException.of(PalmErrorKind.unknown).message;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 12.5,
                color: HeritageColors.inkLabel,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            HeritageCapsButton(
              label: 'Thử lại',
              leading: Icons.refresh_rounded,
              onPressed: onRetry,
            ),
            const SizedBox(height: 10),
            HeritageCapsButton(
              label: 'Quay lại',
              tone: HeritageTone.gold,
              onPressed: onBack,
            ),
          ],
        ),
      ),
    );
  }
}
