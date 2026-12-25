import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_confirm_sheet.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../domain/palm_error.dart';
import '../../state/palm_history_state.dart';
import '../palm_confirm.dart';
import '../providers/palm_history_provider.dart';
import '../widgets/history/palm_scan_tile.dart';

/// "Kết quả cũ": các lần quét đã lưu. Bấm để mở lại, giữ/nhấn "⋯" để đổi tên
/// hoặc xóa; cuối danh sách có nút xóa toàn bộ (quyền xóa theo NĐ13).
class PalmHistoryPage extends ConsumerWidget {
  const PalmHistoryPage({super.key});

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoute.palm);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(palmHistoryProvider.select((s) => s.phase));
    final empty = ref.watch(palmHistoryProvider.select((s) => s.isEmpty));
    return HeritageScaffold(
      title: 'Kết Quả Cũ',
      onBack: () => _back(context),
      body: switch (phase) {
        PalmHistoryPhase.idle ||
        PalmHistoryPhase.loading when empty => const Center(
          child: CircularProgressIndicator(color: HeritageColors.crimson),
        ),
        PalmHistoryPhase.error when empty => _Message(
          title: 'Chưa tải được lịch sử',
          message:
              ref.read(palmHistoryProvider).errorMessage ??
              PalmException.of(PalmErrorKind.unknown).message,
          action: 'Thử lại',
          onAction: () => ref.read(palmHistoryProvider.notifier).load(),
        ),
        _ when empty => _Message(
          title: 'Chưa có lần quét nào',
          message:
              'Quét bàn tay đầu tiên để xem bản đồ chỉ tay và 16 hồi luận giải.',
          action: 'Quét tay ngay',
          onAction: () => _back(context),
        ),
        _ => const _List(),
      },
    );
  }
}

class _List extends ConsumerWidget {
  const _List();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(palmHistoryProvider.select((s) => s.items));
    final total = ref.watch(palmHistoryProvider.select((s) => s.total));
    final loadingMore = ref.watch(
      palmHistoryProvider.select((s) => s.loadingMore),
    );
    final controller = ref.read(palmHistoryProvider.notifier);
    return RefreshIndicator(
      color: HeritageColors.crimson,
      onRefresh: controller.load,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          // Gần cuối danh sách thì tải trang kế tiếp.
          if (n.metrics.extentAfter < 320) controller.loadMore();
          return false;
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              sliver: SliverToBoxAdapter(
                child: Text(
                  '$total lần quét',
                  style: HeritageText.sans(
                    size: 11,
                    weight: 600,
                    color: HeritageColors.inkLabel,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
              sliver: SliverList.builder(
                itemCount: items.length,
                findChildIndexCallback: (key) {
                  final id = (key as ValueKey<String>).value;
                  final i = items.indexWhere((s) => s.scanId == id);
                  return i < 0 ? null : i;
                },
                itemBuilder: (_, i) => Padding(
                  key: ValueKey(items[i].scanId),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: PalmScanTile(scan: items[i]),
                ),
              ),
            ),
            if (loadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: HeritageColors.crimson,
                      ),
                    ),
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: _DeleteAll()),
          ],
        ),
      ),
    );
  }
}

class _DeleteAll extends ConsumerWidget {
  const _DeleteAll();

  Future<void> _run(BuildContext context, WidgetRef ref) async {
    final ok = await showPalmConfirm(
      context,
      const HeritageConfirmSheet(
        title: 'Xóa toàn bộ lịch sử?',
        eyebrow: 'QUYỀN XÓA THEO NĐ13',
        tone: HeritageConfirmTone.danger,
        message:
            'Mọi ảnh bàn tay và bài luận giải đã lưu trong tài khoản sẽ bị xóa.',
        warningTitle: 'Không thể hoàn tác',
        bullets: [
          'Xóa tất cả lần quét, không chỉ những lần đang hiện.',
          'Muốn xem lại bạn phải quét lại từ đầu.',
        ],
        confirmLabel: 'Xóa tất cả',
        cancelLabel: 'Giữ lại',
      ),
    );
    if (!ok || !context.mounted) return;
    try {
      final count = await ref.read(palmHistoryProvider.notifier).removeAll();
      if (context.mounted) {
        showHeritageSnack(context, 'Đã xóa $count lần quét.');
      }
    } on PalmException catch (error) {
      if (context.mounted) showHeritageSnack(context, error.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: EdgeInsets.fromLTRB(
      14,
      18,
      14,
      28 + MediaQuery.paddingOf(context).bottom,
    ),
    child: Center(
      child: TextButton.icon(
        onPressed: () => _run(context, ref),
        icon: const Icon(
          Icons.delete_sweep_outlined,
          size: 18,
          color: HeritageColors.crimson,
        ),
        label: Text(
          'Xóa toàn bộ lịch sử NĐ13',
          style: HeritageText.sans(
            size: 11.5,
            weight: 600,
            color: HeritageColors.crimson,
          ),
        ),
      ),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({
    required this.title,
    required this.message,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String message;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: HeritageFrame(
        style: HeritageFrameStyle.cardCompact,
        fillWidth: true,
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: HeritageText.serif(
                size: 13.5,
                color: HeritageColors.crimson,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 11,
                weight: 400,
                color: HeritageColors.inkLabel,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            HeritageCapsButton(
              label: action,
              size: HeritageCapsSize.pill,
              fontSize: 11,
              onPressed: onAction,
            ),
          ],
        ),
      ),
    ),
  );
}
