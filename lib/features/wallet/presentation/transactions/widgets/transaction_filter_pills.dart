import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../providers/transaction_providers.dart';
import '../../transaction_history_controller.dart';

/// Ba nút lọc "Tất cả / Nạp Xu / Chi tiêu Xu": nút đang chọn đỏ son, còn lại
/// vàng. Chỉ theo dõi bộ lọc hiện tại.
class TransactionFilterPills extends ConsumerWidget {
  const TransactionFilterPills({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(transactionFilterProvider);
    final notifier = ref.read(transactionHistoryControllerProvider.notifier);
    return RepaintBoundary(
      child: Row(
        children: [
          for (final filter in TransactionFilter.values) ...[
            if (filter != TransactionFilter.values.first)
              const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                selected: filter == current,
                child: HeritageCapsButton(
                  label: filter.label,
                  expand: true,
                  size: HeritageCapsSize.pill,
                  fontSize: 11,
                  tone: filter == current
                      ? HeritageTone.crimson
                      : HeritageTone.gold,
                  onPressed: () => notifier.selectFilter(filter),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
