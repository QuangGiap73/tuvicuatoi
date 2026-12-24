import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/heritage_progress_bar.dart';
import '../../providers/reading_catalog_providers.dart';

/// "Tiến độ khai mở sớ luận": đã mở x/35 mục + nút "Mở trọn bộ".
class ReadingProgressCard extends ConsumerWidget {
  const ReadingProgressCard({required this.onUnlockAll, super.key});

  final VoidCallback onUnlockAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(readingProgressProvider);
    final bundle = ref.watch(readingBundleProvider);
    final both = ref.watch(readingBuyOneGetBothProvider);
    final hasData = progress.total > 0;
    return HeritageFrame(
      fillWidth: true,
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'TIẾN ĐỘ KHAI MỞ SỚ LUẬN',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: HeritageText.sans(
              size: 9.5,
              weight: 700,
              color: HeritageColors.bronze,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  hasData
                      ? 'Đã mở ${progress.opened} / ${progress.total} mục'
                      : 'Đang tải danh mục…',
                  style: HeritageText.serif(
                    size: 15,
                    weight: 700,
                    color: HeritageColors.crimson,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (hasData)
                HeritageCapsButton(
                  label: progress.isComplete ? 'Đã mở hết' : 'Mở trọn bộ',
                  size: HeritageCapsSize.pill,
                  fontSize: 11,
                  horizontalPadding: 14,
                  decorative: progress.isComplete,
                  onPressed: progress.isComplete || bundle.busy
                      ? null
                      : onUnlockAll,
                ),
            ],
          ),
          const SizedBox(height: 12),
          HeritageProgressBar(
            value: progress.fraction,
            semanticLabel: 'Tiến độ khai mở luận giải',
          ),
          const SizedBox(height: 10),
          _Note(both: both),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.both});
  final bool both;

  @override
  Widget build(BuildContext context) {
    final base = HeritageText.sans(
      size: 10.5,
      weight: 400,
      color: HeritageColors.inkLabel,
      height: 1.5,
    );
    final bold = base.copyWith(fontWeight: FontWeight.w700);
    return Text.rich(
      TextSpan(
        style: base,
        children: both
            ? [
                const TextSpan(text: 'Mở 1 mục được đọc trọn '),
                TextSpan(text: 'Bản Tinh Gọn', style: bold),
                const TextSpan(text: ' & '),
                TextSpan(text: 'Bản Chuyên Sâu', style: bold),
                const TextSpan(text: ' vĩnh viễn.'),
              ]
            : const [
                TextSpan(text: 'Mở 1 mục để đọc trọn nội dung vĩnh viễn.'),
              ],
      ),
    );
  }
}
