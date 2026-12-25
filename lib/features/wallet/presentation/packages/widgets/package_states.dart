import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../providers/top_up_providers.dart';

/// Khung xương tĩnh (không hoạt ảnh) lúc tải danh sách gói.
class PackageSkeleton extends StatelessWidget {
  const PackageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final fill = HeritageColors.gold.withValues(alpha: .28);
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
    return Semantics(
      label: 'Đang tải danh sách gói',
      child: HeritageFrame(
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
        child: Column(
          children: [
            bar(180, 14),
            const SizedBox(height: 14),
            bar(120, 22),
            const SizedBox(height: 22),
            bar(double.infinity, 10),
            const SizedBox(height: 10),
            bar(double.infinity, 10),
            const SizedBox(height: 10),
            bar(200, 10),
          ],
        ),
      ),
    );
  }
}

/// Báo lỗi tải gói hoặc không có gói, kèm nút thử lại khi có hành động.
class PackageNotice extends StatelessWidget {
  const PackageNotice({required this.message, this.onRetry, super.key});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    fillWidth: true,
    padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
    child: Column(
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 11.5,
            height: 1.5,
            color: HeritageColors.inkMuted,
          ),
        ),
        if (onRetry != null) ...[
          const SizedBox(height: 14),
          HeritageCapsButton(
            label: 'Thử lại',
            tone: HeritageTone.crimson,
            size: HeritageCapsSize.pill,
            onPressed: onRetry,
          ),
        ],
      ],
    ),
  );
}

/// Bảng giá tiêu hao Xu của từng tính năng (dữ liệu máy chủ); ẩn khi chưa có.
class FeatureCostCard extends ConsumerWidget {
  const FeatureCostCard({super.key});

  static const _labels = <String, String>{
    'ai_chat': 'Hỏi AI sau khi hết lượt miễn phí',
    'saved_chart': 'Lưu thêm một lá số',
    'reading_section': 'Mở một mục luận giải chuyên sâu',
    'reading_section_doithuong': 'Mở một mục luận giải đời thường',
    'reading_bundle': 'Mở trọn bộ luận giải lá số',
    'compatibility': 'Đối chiếu hợp tuổi và nhân duyên',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final costs = ref.watch(featureCostsProvider).value;
    if (costs == null) return const SizedBox.shrink();
    final entries = [
      for (final entry in _labels.entries)
        if (costs.values.containsKey(entry.key))
          (entry.value, costs.values[entry.key]!),
    ];
    if (entries.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: RepaintBoundary(
        child: HeritageFrame(
          style: HeritageFrameStyle.cardCompact,
          fillWidth: true,
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bảng giá tiêu hao Xu',
                style: HeritageText.serif(
                  size: 13,
                  color: HeritageColors.crimson,
                ),
              ),
              const SizedBox(height: 8),
              for (final (label, cost) in entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(label, style: HeritageText.sans(size: 11)),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$cost Xu',
                        style: HeritageText.sans(
                          size: 11,
                          weight: 700,
                          color: HeritageColors.crimson,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 6),
              Text(
                'Giá cuối cùng được máy chủ xác nhận khi thực hiện giao dịch.',
                style: HeritageText.sans(
                  size: 10,
                  color: HeritageColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
