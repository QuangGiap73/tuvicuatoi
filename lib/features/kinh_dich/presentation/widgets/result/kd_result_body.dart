import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/kd_interpret_provider.dart';
import '../../providers/kd_result_provider.dart';
import '../../providers/kd_result_tab_provider.dart';
import '../kd_notice_card.dart';
import '../kd_pill_tabs.dart';
import '../kd_section_heading.dart';
import 'kd_board_table.dart';
import 'kd_chuhy_view.dart';
import 'kd_ho_card.dart';
import 'kd_interpret_card.dart';
import 'kd_result_header.dart';
import 'kd_ti_yong_card.dart';

/// Thân màn lá quẻ: thanh 3 tab ghim phía trên, dưới là nội dung của tab đang
/// chọn. Chỉ dựng tab đang xem (nhẹ cho máy yếu); vị trí cuộn của từng tab
/// được nhớ bằng `PageStorageKey`.
class KdResultBody extends ConsumerWidget {
  const KdResultBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(kdResultTabProvider);
    final hasReading = ref.watch(kdInterpretProvider.select((s) => s.hasText));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
          child: KdPillTabs(
            labels: [for (final t in KdResultTab.values) t.label],
            selected: tab.index,
            onSelect: (i) => ref
                .read(kdResultTabProvider.notifier)
                .select(KdResultTab.values[i]),
            badgeIndex: hasReading ? KdResultTab.ai.index : null,
            badgeHint: 'Đã có bài luận giải',
          ),
        ),
        Expanded(child: _TabBody(tab: tab)),
      ],
    );
  }
}

class _TabBody extends ConsumerWidget {
  const _TabBody({required this.tab});

  final KdResultTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(kdResultProvider)!;
    final header = KdResultHeader(cast: result.cast, question: result.question);
    final children = switch (tab) {
      KdResultTab.reading => [
        header,
        const KdSectionHeading('CHU HY BẢN NGHĨA'),
        KdChuHyView(cast: result.cast),
        const KdSectionHeading('QUẺ HỖ · DIỄN BIẾN ẨN'),
        KdHoCard(cast: result.cast),
        // Quẻ tĩnh hoặc cả hai quái đều động thì máy chủ không phân Thể – Dụng:
        // không hiện gì thay vì một khung rỗng.
        if (result.cast.tiYong.canShow) ...[
          const KdSectionHeading('THỂ · DỤNG (MAI HOA)'),
          KdTiYongCard(tiYong: result.cast.tiYong),
        ],
        const SizedBox(height: 14),
        KdNoticeCard(
          title: 'Muốn đọc sâu hơn?',
          message:
              'AI đọc riêng lá quẻ theo đúng câu hỏi của bạn, kết hợp Bản '
              'quái, Biến quái và bảng Nạp Giáp.',
          actionLabel: 'Xem luận giải AI',
          onAction: () =>
              ref.read(kdResultTabProvider.notifier).select(KdResultTab.ai),
        ),
      ],
      KdResultTab.board => [
        header,
        const KdSectionHeading('BẢNG NẠP GIÁP LỤC HÀO'),
        KdBoardTable(cast: result.cast),
      ],
      KdResultTab.ai => [
        header,
        const SizedBox(height: 14),
        const KdInterpretCard(),
      ],
    };
    // Vùng cuộn dựng lười, mỗi khối một lớp vẽ riêng.
    return CustomScrollView(
      key: PageStorageKey<String>('kd-result-${tab.name}'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
          sliver: SliverList.list(children: children),
        ),
      ],
    );
  }
}
