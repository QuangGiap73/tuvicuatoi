import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../providers/payment_order_providers.dart';
import 'widgets/order_skeleton.dart';
import 'widgets/order_tile.dart';

/// Danh sách đơn thanh toán (nạp Xu / gói hội viên). Trang chỉ ghép khối; vùng
/// danh sách tự theo dõi đúng dữ liệu của nó và dựng dòng lười.
class PaymentOrdersPage extends ConsumerStatefulWidget {
  const PaymentOrdersPage({super.key});

  @override
  ConsumerState<PaymentOrdersPage> createState() => _PaymentOrdersPageState();
}

class _PaymentOrdersPageState extends ConsumerState<PaymentOrdersPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.read(paymentOrdersControllerProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) => HeritageScaffold(
    title: 'Đơn Thanh Toán',
    onBack: () =>
        context.canPop() ? context.pop() : context.go(AppRoute.wallet),
    body: RefreshIndicator(
      color: HeritageColors.crimson,
      onRefresh: () =>
          ref.read(paymentOrdersControllerProvider.notifier).load(force: true),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Đơn mua Xu và gói Hội viên của bạn',
                textAlign: TextAlign.center,
                style: HeritageText.sans(
                  size: 11,
                  color: HeritageColors.inkMuted,
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          const _Body(),
          SliverToBoxAdapter(
            child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 24),
          ),
        ],
      ),
    ),
  );
}

class _Body extends ConsumerWidget {
  const _Body();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(paymentOrdersStatusProvider);
    return switch (status.stage) {
      PaymentOrdersStage.loading => const SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 14),
        sliver: SliverToBoxAdapter(child: _Skeleton()),
      ),
      PaymentOrdersStage.failed => SliverToBoxAdapter(
        child: _Message(
          text: status.error ?? 'Không thể tải danh sách đơn.',
          action: 'Thử lại',
          onAction: () => ref
              .read(paymentOrdersControllerProvider.notifier)
              .load(force: true),
        ),
      ),
      PaymentOrdersStage.empty => SliverToBoxAdapter(
        child: _Message(
          text: 'Bạn chưa có đơn thanh toán nào.',
          action: 'Nạp Xu / VIP',
          onAction: () => context.push(AppRoute.coinPackages),
        ),
      ),
      PaymentOrdersStage.data => const _Rows(),
    };
  }
}

class _Rows extends ConsumerWidget {
  const _Rows();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(paymentOrderRowsProvider);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      sliver: SliverList.separated(
        itemCount: rows.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, index) {
          final row = rows[index];
          return OrderTile(
            row: row,
            onTap: () => context.push(
              '${AppRoute.paymentOrders}/${Uri.encodeComponent(row.id)}',
            ),
          );
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.action, this.onAction});

  final String text;
  final String action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 28),
    child: Column(
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 12.5,
            weight: 600,
            color: HeritageColors.inkMuted,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 14),
        HeritageCapsButton(label: action, onPressed: onAction),
      ],
    ),
  );
}

/// Khung xương tĩnh lúc tải lần đầu (không hoạt ảnh, đỡ tốn pin).
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Đang tải đơn thanh toán',
    child: const OrderSkeletonList(count: 4),
  );
}
