import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_controls.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/coin_transaction_view.dart';

/// Một dòng giao dịch: huy hiệu loại, tên + mã + giờ, số Xu đậm bên phải.
/// Thuần hiển thị (mọi chuỗi đã chuẩn bị trong [CoinTransactionRow]).
class TransactionTile extends StatelessWidget {
  const TransactionTile({required this.row, super.key});

  final CoinTransactionRow row;

  static const _income = Color(0xFF065F46);
  static const _spend = Color(0xFF991B1B);

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Semantics(
      container: true,
      label: '${row.title}, ${row.amountLabel}, ${row.time}',
      excludeSemantics: true,
      child: HeritageFrame(
        style: HeritageFrameStyle.cardCompact,
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Row(
          children: [
            HeritageIconBadge(
              icon: row.kind.icon,
              light: row.kind.gift,
              size: 36,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    row.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: HeritageText.sans(
                      size: 12,
                      weight: 700,
                      color: const Color(0xFF2A1D17),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      children: [
                        if (row.code.isNotEmpty)
                          TextSpan(
                            text: '${row.code}  ·  ',
                            style: HeritageText.sans(
                              size: 10,
                              weight: 600,
                              color: const Color(0xFF8B6933),
                            ),
                          ),
                        TextSpan(
                          text: row.time,
                          style: HeritageText.sans(
                            size: 10,
                            color: HeritageColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              row.amountLabel,
              style: HeritageText.sans(
                size: 12.5,
                weight: 700,
                color: row.isIncome ? _income : _spend,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
