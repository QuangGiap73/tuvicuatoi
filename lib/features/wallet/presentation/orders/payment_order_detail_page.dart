import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../domain/payment_order_view.dart';
import '../../domain/wallet_models.dart';
import '../providers/payment_order_providers.dart';
import 'widgets/order_receipt_card.dart';
import 'widgets/order_skeleton.dart';

/// Chi tiết một đơn (biên lai). Kéo xuống để tải lại trạng thái mới nhất.
class PaymentOrderDetailPage extends ConsumerWidget {
  const PaymentOrderDetailPage({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(paymentOrderDetailProvider(orderId));
    return HeritageScaffold(
      title: 'Chi Tiết Đơn Thanh Toán',
      onBack: () =>
          context.canPop() ? context.pop() : context.go(AppRoute.paymentOrders),
      body: RefreshIndicator(
        color: HeritageColors.crimson,
        onRefresh: () async {
          ref.invalidate(paymentOrderDetailProvider(orderId));
          try {
            await ref.read(paymentOrderDetailProvider(orderId).future);
          } catch (_) {
            // Lỗi đã hiện trên trang (nút Thử lại); không ném thêm ở đây.
          }
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                14,
                14,
                14,
                MediaQuery.paddingOf(context).bottom + 28,
              ),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: detail.when(
                      loading: () => Semantics(
                        label: 'Đang tải đơn thanh toán',
                        child: const OrderSkeletonList(count: 1),
                      ),
                      error: (error, _) => _Failed(
                        message: _message(error),
                        onRetry: () =>
                            ref.invalidate(paymentOrderDetailProvider(orderId)),
                      ),
                      data: (order) => _Loaded(order: order, orderId: orderId),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _message(Object error) {
    final text = error.toString().replaceFirst(
      RegExp(r'^\w*Exception:\s*'),
      '',
    );
    return text.isEmpty ? 'Không thể tải chi tiết đơn thanh toán.' : text;
  }
}

class _Loaded extends ConsumerWidget {
  const _Loaded({required this.order, required this.orderId});

  final PaymentOrder order;
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stage = PaymentOrderStage.of(order);
    return Column(
      children: [
        OrderReceiptCard(order: order),
        const SizedBox(height: 14),
        if (stage == PaymentOrderStage.pending) ...[
          Text(
            'Đơn đang chờ thanh toán. Kéo xuống hoặc bấm nút dưới để cập nhật.',
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 11,
              color: HeritageColors.inkMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          HeritageCapsButton(
            label: 'Cập nhật trạng thái',
            tone: HeritageTone.gold,
            expand: true,
            onPressed: () =>
                ref.invalidate(paymentOrderDetailProvider(orderId)),
          ),
        ] else if (stage.isProblem || stage == PaymentOrderStage.expired) ...[
          Text(
            'Đã thanh toán nhưng chưa nhận được Xu? Hãy nhắn cho CSKH kèm mã '
            'đơn để được kiểm tra.',
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 11,
              color: HeritageColors.inkMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          HeritageCapsButton(
            label: 'Liên hệ CSKH',
            expand: true,
            onPressed: () => context.push(AppRoute.customerSupport),
          ),
        ],
      ],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
    child: Column(
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 12,
            color: HeritageColors.inkMuted,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 14),
        HeritageCapsButton(label: 'Thử lại', onPressed: onRetry),
      ],
    ),
  );
}
