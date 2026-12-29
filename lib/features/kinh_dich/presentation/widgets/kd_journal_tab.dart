import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/router/auth_route_policy.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/kd_error.dart';
import '../../state/kd_journal_state.dart';
import '../../state/kd_hub_state.dart';
import '../providers/kd_journal_provider.dart';
import 'journal/kd_journal_filters.dart';
import 'journal/kd_reading_card.dart';
import 'kd_notice_card.dart';

/// Tab "Sổ Quẻ" (KD-05): các lá quẻ đã lưu, lọc / tìm, xem lại, xóa.
///
/// Là một vùng cuộn riêng (danh sách dựng lười, cuộn tới cuối thì tải thêm)
/// và là một màn riêng như thiết kế KD-05 (không có hàng tab).
class KdJournalTab extends ConsumerStatefulWidget {
  const KdJournalTab({required this.onCast, super.key});

  /// Chuyển sang tab Gieo Quẻ (từ trạng thái sổ trống).
  final VoidCallback onCast;

  @override
  ConsumerState<KdJournalTab> createState() => _KdJournalTabState();
}

class _KdJournalTabState extends ConsumerState<KdJournalTab> {
  late final KdJournalController _journal;

  @override
  void initState() {
    super.initState();
    _journal = ref.read(kdJournalProvider.notifier);
  }

  @override
  void dispose() {
    // Rời tab thì bỏ bộ lọc, để Kho Lưu Trữ luôn thấy toàn bộ sổ.
    Future.microtask(_journal.resetFilter);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(authSessionUserIdProvider) != null;
    final view = ref.watch(
      kdJournalProvider.select(
        (s) => (
          phase: s.phase,
          count: s.items.length,
          empty: s.isJournalEmpty,
          error: s.error,
          filtered: !s.filter.isEmpty,
          hasMore: s.hasMore,
          loadingMore: s.loadingMore,
        ),
      ),
    );
    final notifier = ref.read(kdJournalProvider.notifier);
    final top = SliverPadding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      sliver: SliverList.list(
        children: [
          if (signedIn && !view.empty) ...[
            const _Summary(),
            const SizedBox(height: 12),
            const KdJournalFilters(),
          ],
        ],
      ),
    );

    Widget? note;
    if (!signedIn) {
      note = KdNoticeCard(
        title: 'Đăng nhập để xem sổ quẻ',
        message:
            'Sổ quẻ lưu các lá quẻ bạn đã gieo và bài luận giải, '
            'đồng bộ theo tài khoản.',
        actionLabel: 'Đăng nhập',
        onAction: () => context.push(
          AuthRoutePolicy.loginLocation(
            '${AppRoute.kinhDich}?tab=${KdHubTab.journal.key}',
          ),
        ),
      );
    } else if (view.count == 0 && view.error != null) {
      note = KdNoticeCard(
        title: 'Chưa tải được sổ quẻ',
        message: view.error!.message,
        actionLabel: 'Thử lại',
        onAction: notifier.load,
      );
    } else if (view.count == 0 &&
        (view.phase == KdJournalPhase.loading ||
            view.phase == KdJournalPhase.idle)) {
      note = const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: HeritageColors.crimson,
            ),
          ),
        ),
      );
    } else if (view.empty) {
      note = KdNoticeCard(
        title: 'Sổ quẻ còn trống',
        message:
            'Các lá quẻ bạn lưu sẽ nằm ở đây để xem lại bất cứ lúc nào. '
            'Gieo một quẻ rồi bấm "Lưu Sổ Quẻ".',
        actionLabel: 'Gieo quẻ',
        onAction: widget.onCast,
      );
    } else if (view.count == 0) {
      note = const KdNoticeCard(
        title: 'Không tìm thấy',
        message: 'Không có lá quẻ nào khớp với bộ lọc hiện tại.',
      );
    }

    return RefreshIndicator(
      color: HeritageColors.crimson,
      onRefresh: signedIn ? notifier.load : () async {},
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          top,
          if (note != null)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
              sliver: SliverToBoxAdapter(child: note),
            )
          else
            const _List(),
        ],
      ),
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(
      kdJournalProvider.select(
        (s) => (all: s.totalAll, shown: s.total, filtered: !s.filter.isEmpty),
      ),
    );
    final text = view.filtered
        ? '${view.shown} quẻ khớp · ${view.all} quẻ đã lưu'
        : '${view.all} quẻ đã lưu';
    return Text(
      text,
      style: HeritageText.sans(
        size: 12.5,
        weight: 600,
        color: HeritageColors.inkLabel,
      ),
    );
  }
}

class _List extends ConsumerWidget {
  const _List();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(kdJournalProvider.select((s) => s.items));
    final hasMore = ref.watch(kdJournalProvider.select((s) => s.hasMore));
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
      sliver: SliverList.builder(
        itemCount: items.length + (hasMore ? 1 : 0),
        findChildIndexCallback: (key) {
          if (key is! ValueKey<String>) return null;
          final index = items.indexWhere((r) => r.id == key.value);
          return index < 0 ? null : index;
        },
        itemBuilder: (_, i) {
          if (i >= items.length) {
            return const _LoadMore(key: ValueKey('kd-journal-more'));
          }
          return Padding(
            key: ValueKey(items[i].id),
            padding: const EdgeInsets.only(bottom: 8),
            child: KdReadingCard(reading: items[i]),
          );
        },
      ),
    );
  }
}

/// Dòng cuối danh sách: vừa cuộn tới đây là tải trang kế tiếp. Lỗi tải thêm
/// thì hiện nút thử lại (không tự lặp).
class _LoadMore extends ConsumerStatefulWidget {
  const _LoadMore({super.key});

  @override
  ConsumerState<_LoadMore> createState() => _LoadMoreState();
}

class _LoadMoreState extends ConsumerState<_LoadMore> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(kdJournalProvider).error == null) {
        ref.read(kdJournalProvider.notifier).loadMore();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final error = ref.watch(kdJournalProvider.select((s) => s.error));
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Text(
              error.kind == KdErrorKind.offline
                  ? error.message
                  : 'Chưa tải thêm được.',
              textAlign: TextAlign.center,
              style: HeritageText.sans(size: 12, color: HeritageColors.crimson),
            ),
            const SizedBox(height: 8),
            HeritageCapsButton(
              label: 'Tải thêm',
              tone: HeritageTone.gold,
              size: HeritageCapsSize.pill,
              fontSize: 11,
              onPressed: ref.read(kdJournalProvider.notifier).loadMore,
            ),
          ],
        ),
      );
    }
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: HeritageColors.crimson,
          ),
        ),
      ),
    );
  }
}
