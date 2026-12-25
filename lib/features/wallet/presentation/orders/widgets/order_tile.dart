import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/payment_order_view.dart';

/// Một dòng trong danh sách đơn: huy hiệu trạng thái, tên gói, Xu + giờ, số
/// tiền và nhãn trạng thái. Thuần hiển thị.
class OrderTile extends StatelessWidget {
  const OrderTile({required this.row, required this.onTap, super.key});

  final PaymentOrderRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final stage = row.stage;
    return RepaintBoundary(
      child: Semantics(
        button: true,
        label: '${row.title}, ${row.amount}, ${stage.label}, ${row.subtitle}',
        excludeSemantics: true,
        child: HeritageFrame(
          style: HeritageFrameStyle.cardCompact,
          fillWidth: true,
          shadow: false,
          padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
          onTap: onTap,
          child: Row(
            children: [
              StageBadge(stage: stage, size: 38),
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
                    if (row.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        row.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: HeritageText.sans(
                          size: 10,
                          color: HeritageColors.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    row.amount,
                    style: HeritageText.sans(
                      size: 12.5,
                      weight: 700,
                      color: HeritageColors.crimson,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stage.label,
                    style: HeritageText.sans(
                      size: 10,
                      weight: 700,
                      color: stage.color,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: HeritageColors.bronze,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Huy hiệu tròn màu theo trạng thái (nền ngà, viền + icon màu trạng thái).
class StageBadge extends StatelessWidget {
  const StageBadge({required this.stage, this.size = 38, super.key});

  final PaymentOrderStage stage;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFDF9), Color(0xFFF4E5C5)],
      ),
      border: Border.all(color: stage.color, width: 1.4),
    ),
    child: Icon(stage.icon, size: size * .5, color: stage.color),
  );
}
