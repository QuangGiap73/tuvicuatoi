import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/palm_billing.dart';
import 'palm_coupon_box.dart';
import 'palm_product_card.dart';

/// Giá gốc → ưu đãi → số Xu phải trả. Chỉ hiện khi máy chủ đã giảm giá; không
/// có ưu đãi thì giá đã nằm trên thẻ gói và nút mở khóa.
class PalmPriceLines extends StatelessWidget {
  const PalmPriceLines({required this.quote, super.key});

  final PalmCoinQuote quote;

  @override
  Widget build(BuildContext context) {
    if (quote.discountCoins <= 0) return const SizedBox.shrink();
    return Column(
      children: [
        _Line(
          label: 'Giá gốc',
          value: '${coinText(quote.subtotalCoins)} Xu',
          color: HeritageColors.inkMuted,
        ),
        const SizedBox(height: 4),
        _Line(
          label: 'Ưu đãi',
          value: '−${coinText(quote.discountCoins)} Xu',
          color: palmDiscountGreen,
        ),
        const SizedBox(height: 4),
        _Line(
          label: 'Cần trả',
          value: '${coinText(quote.totalCoins)} Xu',
          color: HeritageColors.crimson,
          bold: true,
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.value,
    required this.color,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = HeritageText.sans(
      size: 12,
      weight: bold ? 700 : 500,
      color: color,
    );
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    );
  }
}
