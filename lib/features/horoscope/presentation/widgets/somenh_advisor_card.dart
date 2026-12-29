import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/protected_navigation.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_seal.dart';
import '../../domain/archive.dart';
import '../controllers/archive_providers.dart';

/// Câu hỏi gợi ý cho Cố Vấn AI. Chỉ gợi ý những gì dữ liệu hiện có (Tử Vi,
/// vận ngày) trả lời được; câu liên trụ sẽ thêm khi các trụ khác ra mắt.
const somenhSuggestedPrompts = [
  'Cung Tài Bạch trong lá số của tôi nói gì về năm nay?',
  'Vận hạn hôm nay của tôi thế nào, nên làm và tránh điều gì?',
];

class SoMenhAdvisorCard extends ConsumerWidget {
  const SoMenhAdvisorCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connected = connectedPillars(
      savedCharts: ref.watch(savedChartCountProvider),
      palmScans: ref.watch(savedPalmCountProvider),
      kdReadings: ref.watch(savedKdCountProvider),
    );
    return HeritageDarkPanel(
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const HeritageSeal(icon: HeritageIcons.pillarTuvi, size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '✦ ĐỐI CHIẾU LIÊN TRỤ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.sans(
                        size: 9.5,
                        weight: 600,
                        color: const Color(0xFFF0D388),
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Cố Vấn Huyền Học AI',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.serif(
                        size: 13.5,
                        color: HeritageColors.silkIvory,
                      ),
                    ),
                    Text(
                      'Đã kết nối $connected/5 trụ',
                      style: HeritageText.sans(
                        size: 10.5,
                        weight: 400,
                        color: const Color(0xD9F7F1E5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              HeritageCapsButton(
                label: 'Mở Chat',
                size: HeritageCapsSize.pill,
                fontSize: 11,
                horizontalPadding: 14,
                onPressed: () => openAiChat(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < somenhSuggestedPrompts.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            _PromptRow(
              text: somenhSuggestedPrompts[i],
              onTap: () =>
                  openAiChat(context, ref, prompt: somenhSuggestedPrompts[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _PromptRow extends StatelessWidget {
  const _PromptRow({required this.text, required this.onTap});
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.cardDarkTile,
    shadow: false,
    fillWidth: true,
    padding: const EdgeInsets.fromLTRB(16, 11, 12, 11),
    onTap: onTap,
    child: Row(
      children: [
        Expanded(
          child: Text(
            '“$text”',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: HeritageText.sans(
              size: 11,
              weight: 400,
              color: const Color(0xFFF7F1E5),
            ),
          ),
        ),
        const SizedBox(width: 6),
        const HeritageIcon(
          HeritageIcons.chevronRight,
          size: 13,
          color: Color(0xFFF0D388),
        ),
      ],
    ),
  );
}
