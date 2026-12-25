import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_background.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../providers/transaction_providers.dart';
import '../transaction_history_controller.dart';
import 'widgets/transaction_balance_card.dart';
import 'widgets/transaction_filter_pills.dart';
import 'widgets/transaction_list_states.dart';
import 'widgets/transaction_tile.dart';

/// SH-03 Lịch Sử Giao Dịch Xu.
///
/// Trang chỉ ghép khối: thẻ số dư, hàng lọc, danh sách. Mỗi khối tự theo dõi
/// phần dữ liệu của nó, nên đổi trang/đổi bộ lọc không dựng lại cả màn hình.
/// Danh sách là `SliverList.builder` (dựng dòng lười, chỉ phần đang thấy) và
/// tự tải thêm khi cuộn gần cuối.
class CoinTransactionsPage extends ConsumerStatefulWidget {
  const CoinTransactionsPage({super.key});

  @override
  ConsumerState<CoinTransactionsPage> createState() =>
      _CoinTransactionsPageState();
}

class _CoinTransactionsPageState extends ConsumerState<CoinTransactionsPage> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    // Mở lại màn hình: chỉ tải lại khi bản đang giữ đã cũ.
    Future.microtask(() {
      if (mounted) {
        ref
            .read(transactionHistoryControllerProvider.notifier)
            .refreshIfStale();
      }
    });
  }

  void _onScroll() {
    if (_scroll.hasClients && _scroll.position.extentAfter < 400) {
      ref.read(transactionHistoryControllerProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HeritageScaffold(
    title: 'Lịch Sử Giao Dịch Xu',
    trailingReserve: 108,
    onBack: () =>
        context.canPop() ? context.pop() : context.go(AppRoute.wallet),
    trailing: HeritageCapsButton(
      label: '+ Nạp Xu',
      size: HeritageCapsSize.pill,
      fontSize: 11,
      horizontalPadding: 12,
      onPressed: () => context.push(AppRoute.coinPackages),
    ),
    body: RefreshIndicator(
      color: HeritageColors.crimson,
      onRefresh: ref
          .read(transactionHistoryControllerProvider.notifier)
          .refresh,
      child: CustomScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(14, 14, 14, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  TransactionBalanceCard(),
                  SizedBox(height: 14),
                  TransactionFilterPills(),
                  SizedBox(height: 18),
                  HeritageSectionTitle('SỔ NHẬT KÝ GIAO DỊCH'),
                  SizedBox(height: 14),
                ],
              ),
            ),
          ),
          const _Body(),
          SliverPadding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + 20,
            ),
            sliver: const SliverToBoxAdapter(child: TransactionFooter()),
          ),
        ],
      ),
    ),
  );
}

/// Vùng danh sách: chọn giữa khung xương / lỗi / rỗng / các dòng.
class _Body extends ConsumerWidget {
  const _Body();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(transactionListStatusProvider);
    return switch (status.stage) {
      TransactionListStage.loading => const SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 14),
        sliver: SliverToBoxAdapter(child: TransactionSkeleton()),
      ),
      TransactionListStage.failed => SliverToBoxAdapter(
        child: TransactionLoadFailed(message: status.error),
      ),
      TransactionListStage.empty => const SliverToBoxAdapter(
        child: TransactionEmpty(),
      ),
      TransactionListStage.data => const _Rows(),
    };
  }
}

class _Rows extends ConsumerWidget {
  const _Rows();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(transactionRowsProvider);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      sliver: SliverList.separated(
        itemCount: rows.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, index) =>
            TransactionTile(key: ValueKey(rows[index].id), row: rows[index]),
      ),
    );
  }
}
