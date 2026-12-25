import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../home/domain/home_greeting.dart';
import '../../providers/transaction_providers.dart';

/// Thẻ "SỐ DƯ HIỆN TẠI" + tổng đã nhận / đã dùng. Chỉ dựng lại khi ba con số
/// này đổi.
class TransactionBalanceCard extends ConsumerWidget {
  const TransactionBalanceCard({super.key});

  static const _income = Color(0xFF15803D);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(transactionSummaryProvider);
    // Chưa tải xong thì chưa có số liệu: hiện "—" thay vì "0 Xu" gây hiểu nhầm.
    final loaded = summary.balance != null;
    return RepaintBoundary(
      child: HeritageFrame(
        style: HeritageFrameStyle.card,
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(26, 20, 22, 20),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'SỐ DƯ HIỆN TẠI',
                    style: HeritageText.sans(
                      size: 10.5,
                      weight: 600,
                      color: const Color(0xFF8B6933),
                      letterSpacing: .8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const HeritageIcon(
                        HeritageIcons.coin,
                        size: 18,
                        color: HeritageColors.crimson,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            summary.balance == null
                                ? '— Xu'
                                : '${formatCoins(summary.balance!)} Xu',
                            style: HeritageText.serif(
                              size: 22,
                              weight: 700,
                              color: HeritageColors.crimson,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Co lại vừa khít khi màn hẹp/chữ hệ thống lớn thay vì tràn.
            Flexible(
              flex: 2,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Total(
                      label: 'Đã nhận: ',
                      value: loaded
                          ? '+${formatCoins(summary.earned)} Xu'
                          : '—',
                      color: _income,
                    ),
                    const SizedBox(height: 6),
                    _Total(
                      label: 'Đã dùng: ',
                      value: loaded ? '-${formatCoins(summary.spent)} Xu' : '—',
                      color: HeritageColors.crimson,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: label,
          style: HeritageText.sans(size: 10.5, color: HeritageColors.inkMuted),
        ),
        TextSpan(
          text: value,
          style: HeritageText.sans(size: 10.5, weight: 700, color: color),
        ),
      ],
    ),
  );
}
