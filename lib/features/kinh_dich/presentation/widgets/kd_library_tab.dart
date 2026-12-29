import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/kd_error.dart';
import '../../domain/kd_hexagram.dart';
import '../../domain/kd_hexagram_index.dart';
import '../../domain/kd_library.dart';
import '../../state/kd_library_state.dart';
import '../providers/kd_library_provider.dart';
import '../providers/kd_library_view_provider.dart';
import 'kd_notice_card.dart';
import 'library/kd_hexagram_card.dart';
import 'library/kd_hexagram_matrix.dart';
import 'library/kd_library_controls.dart';

void _open(BuildContext context, KdHexagram h) =>
    context.push(AppRoute.kinhDichHexagram(h.id));

/// Tab "64 Quẻ" (KD-03): tìm nhanh, lọc 8 cung, lưới thẻ hoặc ma trận 8×8.
///
/// Là một màn riêng (như thiết kế KD-03, không có hàng tab) với vùng cuộn dựng
/// lười.
class KdLibraryTab extends ConsumerWidget {
  const KdLibraryTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(kdHexagramIndexProvider);
    final top = SliverPadding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      sliver: SliverList.list(
        children: [
          if (library.hasValue) ...[
            const KdLibraryControls(),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
    final body = library.when(
      skipLoadingOnReload: true,
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(
            child: CircularProgressIndicator(color: HeritageColors.crimson),
          ),
        ),
      ),
      error: (error, _) => SliverPadding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
        sliver: SliverToBoxAdapter(
          child: KdNoticeCard(
            title: 'Chưa tải được thư viện quẻ',
            message: error is KdException
                ? error.message
                : KdException.of(KdErrorKind.unknown).message,
            actionLabel: 'Thử lại',
            onAction: () => ref.invalidate(kdHexagramIndexProvider),
          ),
        ),
      ),
      data: (index) => _Library(index: index),
    );
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [top, body],
    );
  }
}

class _Library extends ConsumerWidget {
  const _Library({required this.index});

  final KdHexagramIndex index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(kdLibraryViewProvider);
    final shown = kdFilterHexagrams(
      index,
      query: view.query,
      palace: view.palace,
    );
    final matrix = view.layout == KdLibraryLayout.matrix;
    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          sliver: SliverToBoxAdapter(
            child: Text(
              matrix
                  ? 'Cột: Thượng quái · Hàng: Hạ quái. Chạm một ô để xem quẻ.'
                  : 'Hiển thị ${shown.length} / ${index.all.length} quẻ Chu Dịch'
                        ' · chạm quẻ để xem và giả lập hào động.',
              style: HeritageText.sans(
                size: 12,
                color: HeritageColors.inkLabel,
                height: 1.45,
              ),
            ),
          ),
        ),
        if (matrix)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
            sliver: SliverToBoxAdapter(
              child: KdHexagramMatrix(
                index: index,
                matches: {for (final h in shown) h.id},
                onOpen: (h) => _open(context, h),
              ),
            ),
          )
        else if (shown.isEmpty)
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(14, 0, 14, 28),
            sliver: SliverToBoxAdapter(
              child: KdNoticeCard(
                title: 'Không tìm thấy quẻ',
                message: 'Thử tên khác, số từ 1 đến 64, hoặc bỏ lọc cung.',
              ),
            ),
          )
        else
          _Grid(items: shown),
      ],
    );
  }
}

/// Lưới 2 cột (1 cột khi màn hẹp hoặc chữ rất lớn). Mỗi hàng cao theo thẻ cao
/// nhất của hàng đó nên chữ lớn không bị cắt.
class _Grid extends StatelessWidget {
  const _Grid({required this.items});

  final List<KdHexagram> items;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.crossAxisExtent < 300 || scale > 1.35
              ? 1
              : 2;
          final rows = (items.length / columns).ceil();
          return SliverList.builder(
            itemCount: rows,
            itemBuilder: (context, row) {
              final start = row * columns;
              Widget card(int i) => Expanded(
                child: i < items.length
                    ? KdHexagramCard(
                        key: ValueKey(items[i].id),
                        hexagram: items[i],
                        onTap: () => _open(context, items[i]),
                      )
                    : const SizedBox.shrink(),
              );
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var c = 0; c < columns; c++) ...[
                        if (c > 0) const SizedBox(width: 8),
                        card(start + c),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
