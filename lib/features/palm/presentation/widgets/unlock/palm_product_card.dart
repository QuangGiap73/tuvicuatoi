import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../home/domain/home_greeting.dart';
import '../../../domain/palm_billing.dart';

/// Định dạng số Xu / tiền: 1950 → "1.950".
String coinText(int value) => formatCoins(value);

/// Một gói mở khóa: tên, tóm tắt quyền lợi và giá (Xu, kèm giá tiền tham khảo).
class PalmProductCard extends StatelessWidget {
  const PalmProductCard({
    required this.product,
    required this.selected,
    required this.selectable,
    required this.onTap,
    super.key,
  });

  final PalmProduct product;
  final bool selected;

  /// Có nhiều gói để chọn thì hiện nút chọn tròn.
  final bool selectable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: selectable,
    selected: selected,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected && selectable
              ? HeritageColors.crimson
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: HeritageFrame(
        style: HeritageFrameStyle.cardCompact,
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(20, 16, 18, 16),
        onTap: selectable ? onTap : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (selectable) ...[
              Padding(
                padding: const EdgeInsets.only(top: 2, right: 10),
                child: Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 20,
                  color: HeritageColors.crimson,
                ),
              ),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Toàn văn 16 chương luận giải',
                    style: HeritageText.serif(size: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Mở khóa cả 4 chủ đề: Tính Cách, Sự Nghiệp, Tình Duyên, '
                    'Sức Khỏe.',
                    style: HeritageText.sans(
                      size: 11,
                      color: HeritageColors.inkLabel,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${coinText(product.coinCost)} Xu',
                  style: HeritageText.sans(
                    size: 13,
                    weight: 700,
                    color: HeritageColors.crimson,
                  ),
                ),
                Text(
                  '≈ ${coinText(product.priceVnd)}đ',
                  style: HeritageText.sans(
                    size: 10,
                    color: HeritageColors.inkMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
