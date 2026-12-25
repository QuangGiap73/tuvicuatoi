import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_background.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/payment_order_view.dart';
import '../../../domain/wallet_models.dart';
import 'order_tile.dart';

/// Biên lai của một đơn: trạng thái, tên gói, số tiền và các dòng thông tin.
class OrderReceiptCard extends StatelessWidget {
  const OrderReceiptCard({required this.order, super.key});

  final PaymentOrder order;

  static const _income = Color(0xFF065F46);

  @override
  Widget build(BuildContext context) {
    final stage = PaymentOrderStage.of(order);
    final name = order.productName.trim().isEmpty
        ? 'Đơn thanh toán'
        : order.productName.trim();
    final rows = <(String, String, Color?)>[
      ('Mã đơn', order.orderCode.trim().isEmpty ? '—' : order.orderCode, null),
      ('Loại sản phẩm', productTypeLabel(order.productType), null),
      if (order.coinsGranted > 0 && order.isSuccess)
        ('Xu nhận được', '+${formatInteger(order.coinsGranted)} Xu', _income)
      else if (order.coinsGranted > 0)
        ('Xu của gói', '${formatInteger(order.coinsGranted)} Xu', null),
      if (order.coinBalance != null)
        (
          'Số dư sau giao dịch',
          '${formatInteger(order.coinBalance!)} Xu',
          null,
        ),
      ('Phương thức', paymentMethodLabel(order.method), null),
      ('Ngày tạo', _time(order.createdAt), null),
      if (order.paidAt != null) ('Thanh toán lúc', _time(order.paidAt), null),
      if (order.expiresAt != null && !order.isSuccess)
        ('Hết hạn lúc', _time(order.expiresAt), null),
    ];
    return RepaintBoundary(
      child: HeritageFrame(
        style: HeritageFrameStyle.card,
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(26, 26, 26, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StageBadge(stage: stage, size: 58),
            const SizedBox(height: 12),
            Text(
              stage.headline,
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 11.5,
                weight: 700,
                color: stage.color,
                letterSpacing: .6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              textAlign: TextAlign.center,
              style: HeritageText.serif(
                size: 17,
                weight: 700,
                color: HeritageColors.crimson,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              formatMoney(order.amount),
              style: HeritageText.serif(
                size: 24,
                weight: 700,
                color: HeritageColors.ink,
              ),
            ),
            const SizedBox(height: 14),
            const HeritageLotusDivider(),
            const SizedBox(height: 6),
            for (final (label, value, color) in rows)
              _Row(label: label, value: value, color: color),
          ],
        ),
      ),
    );
  }

  static String _time(DateTime? value) {
    final text = formatOrderTime(value);
    return text.isEmpty ? 'Chưa có thông tin' : text;
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Text(
            label,
            style: HeritageText.sans(
              size: 11.5,
              color: HeritageColors.inkMuted,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 5,
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: HeritageText.sans(
              size: 12,
              weight: 700,
              color: color ?? const Color(0xFF2A1D17),
            ),
          ),
        ),
      ],
    ),
  );
}
