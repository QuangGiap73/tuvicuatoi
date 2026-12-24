import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../providers/ai_chat_providers.dart';

/// Dòng nhỏ báo hạn mức hỏi AI ("Còn 2/3 lượt hỏi miễn phí hôm nay"), lấy từ
/// các trường máy chủ trả về; hết lượt thì báo giá mỗi câu.
class ChatQuotaLine extends ConsumerWidget {
  const ChatQuotaLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quota = ref.watch(aiQuotaProvider);
    final cost = ref.watch(aiQuestionCostProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Text(
        quota.label(cost),
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: HeritageText.sans(
          size: 11,
          weight: 600,
          color: quota.hasFreeQuestion
              ? HeritageColors.bronze
              : HeritageColors.crimson,
        ),
      ),
    );
  }
}
