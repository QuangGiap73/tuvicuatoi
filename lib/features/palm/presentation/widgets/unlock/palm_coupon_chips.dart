import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/palm_coupon.dart';

/// Mã gợi ý của tài khoản: chạm để áp ngay. Mã chưa đủ điều kiện đơn vẫn hiện
/// nhưng mờ đi và ghi rõ điều kiện, để người dùng biết vì sao chưa dùng được.
class PalmCouponChips extends StatelessWidget {
  const PalmCouponChips({
    required this.vouchers,
    required this.subtotalCoins,
    required this.onPick,
    this.limit = 4,
    super.key,
  });

  final List<PalmVoucher> vouchers;
  final int subtotalCoins;

  /// `null` khi chưa thể đổi mã (đang báo giá hoặc đang thanh toán).
  final ValueChanged<String>? onPick;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final usable = <PalmVoucher>[];
    final blocked = <PalmVoucher>[];
    for (final v in vouchers) {
      (v.ineligibleReason(subtotalCoins) == null ? usable : blocked).add(v);
    }
    final shown = [...usable, ...blocked].take(limit).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mã dành cho bạn',
          style: HeritageText.sans(
            size: 11,
            weight: 600,
            color: HeritageColors.inkMuted,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final v in shown)
              _Chip(
                voucher: v,
                reason: v.ineligibleReason(subtotalCoins),
                onTap: onPick == null ? null : () => onPick!(v.code),
              ),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.voucher,
    required this.reason,
    required this.onTap,
  });

  final PalmVoucher voucher;
  final String? reason;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = reason == null && onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: 'Mã ${voucher.code}. ${voucher.name}',
      child: Opacity(
        opacity: reason == null ? 1 : .5,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: HeritageColors.silkIvory,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: HeritageColors.gold),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      voucher.code,
                      style: HeritageText.sans(
                        size: 12,
                        weight: 700,
                        color: HeritageColors.crimson,
                      ),
                    ),
                    Text(
                      reason ?? voucher.benefit,
                      style: HeritageText.sans(
                        size: 10.5,
                        weight: 500,
                        color: HeritageColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
