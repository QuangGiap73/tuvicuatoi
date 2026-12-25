import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../providers/transaction_providers.dart';
import '../../transaction_history_controller.dart';

/// Khung xương lúc tải lần đầu: các thẻ trống tĩnh (không hoạt ảnh, đỡ tốn
/// pin), cùng chiều cao với dòng thật nên danh sách không bị nhảy khi dữ liệu về.
class TransactionSkeleton extends StatelessWidget {
  const TransactionSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Đang tải giao dịch',
    child: Column(
      children: [
        for (var i = 0; i < 4; i++) ...[
          const _SkeletonCard(),
          if (i < 3) const SizedBox(height: 12),
        ],
      ],
    ),
  );
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: HeritageColors.gold.withValues(alpha: .28),
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
    return HeritageFrame(
      style: HeritageFrameStyle.cardCompact,
      fillWidth: true,
      shadow: false,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: HeritageColors.gold.withValues(alpha: .28),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [bar(150, 10), const SizedBox(height: 8), bar(100, 8)],
            ),
          ),
          bar(44, 10),
        ],
      ),
    );
  }
}

/// Không có giao dịch nào trong bộ lọc này.
class TransactionEmpty extends ConsumerWidget {
  const TransactionEmpty({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(transactionFilterProvider);
    final message = switch (filter) {
      TransactionFilter.all => 'Bạn chưa có giao dịch Xu nào.',
      TransactionFilter.topup => 'Bạn chưa nạp Xu lần nào.',
      TransactionFilter.spend => 'Bạn chưa chi tiêu Xu lần nào.',
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: HeritageText.sans(
          size: 12.5,
          weight: 600,
          color: HeritageColors.inkMuted,
        ),
      ),
    );
  }
}

/// Lỗi khi tải lần đầu (chưa có dòng nào).
class TransactionLoadFailed extends ConsumerWidget {
  const TransactionLoadFailed({required this.message, super.key});

  final String? message;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
    child: Column(
      children: [
        Text(
          message ?? 'Không thể tải lịch sử Xu.',
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 12,
            color: HeritageColors.inkMuted,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 14),
        HeritageCapsButton(
          label: 'Thử lại',
          onPressed: ref
              .read(transactionHistoryControllerProvider.notifier)
              .retry,
        ),
      ],
    ),
  );
}

/// Chân danh sách: vòng chờ khi tải thêm, hoặc lỗi + "Thử lại".
class TransactionFooter extends ConsumerWidget {
  const TransactionFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final footer = ref.watch(transactionFooterProvider);
    if (footer.error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(
              footer.error!,
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 11.5,
                weight: 600,
                color: HeritageColors.crimson,
              ),
            ),
            const SizedBox(height: 10),
            HeritageCapsButton(
              label: 'Thử lại',
              tone: HeritageTone.gold,
              size: HeritageCapsSize.pill,
              onPressed: ref
                  .read(transactionHistoryControllerProvider.notifier)
                  .retry,
            ),
          ],
        ),
      );
    }
    if (footer.loadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Center(
          child: SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: HeritageColors.crimson,
            ),
          ),
        ),
      );
    }
    return const SizedBox(height: 8);
  }
}
