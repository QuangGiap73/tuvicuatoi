import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_seal.dart';
import '../../../horoscope/domain/saved_chart.dart';
import '../controllers/ai_chat_controller.dart';

/// Ẩn phần con khi bàn phím mở để khung chat không bị chật. `child` được dựng
/// một lần ở ngoài nên mỗi khung hình của bàn phím chỉ chạy lại hàm này.
class ChatHideOnKeyboard extends StatelessWidget {
  const ChatHideOnKeyboard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      MediaQuery.viewInsetsOf(context).bottom > 0
      ? const SizedBox.shrink()
      : child;
}

/// Thẻ "Quốc Sư Tuệ Chỉ AI" đầu màn: ấn sen, tên lá số đang luận giải và bản
/// mệnh. Chỉ theo dõi `selectedChart`, nên gõ chữ/stream không dựng lại thẻ.
class ChatChartHeader extends ConsumerWidget {
  const ChatChartHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chart = ref.watch(
      aiChatControllerProvider.select((state) => state.selectedChart),
    );
    final year = DateTime.now().year;
    return RepaintBoundary(
      child: HeritageFrame(
        style: HeritageFrameStyle.cardCompact,
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        child: Row(
          children: [
            const HeritageSeal(icon: HeritageIcons.lotusSmall, size: 46),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Quốc Sư Tuệ Chỉ AI',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HeritageText.serif(
                            size: 14.5,
                            color: HeritageColors.crimson,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      _YearChip(year: year),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'Lá số: '),
                        TextSpan(
                          text: chart?.displayName ?? 'chưa chọn',
                          style: HeritageText.sans(
                            size: 12,
                            weight: 700,
                            color: HeritageColors.ink,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HeritageText.sans(
                      size: 12,
                      color: HeritageColors.inkMuted,
                    ),
                  ),
                  if (_summary(chart) case final summary?)
                    Text(
                      summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.sans(
                        size: 11,
                        color: HeritageColors.bronze,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String? _summary(SavedChart? chart) {
    if (chart == null) return null;
    final parts = [
      chart.menh?.trim(),
      chart.cuc?.trim(),
    ].whereType<String>().where((part) => part.isNotEmpty);
    return parts.isEmpty ? null : parts.join(' · ');
  }
}

class _YearChip extends StatelessWidget {
  const _YearChip({required this.year});

  final int year;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      color: HeritageColors.goldHighlight.withValues(alpha: .35),
      border: Border.all(color: HeritageColors.gold),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      child: Text(
        'Lưu Niên $year',
        maxLines: 1,
        style: HeritageText.sans(
          size: 10.5,
          weight: 600,
          color: HeritageColors.bronze,
        ),
      ),
    ),
  );
}
