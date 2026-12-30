import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../domain/pt_advice.dart';
import '../../domain/pt_entitlement.dart';
import '../../domain/pt_format.dart';
import '../providers/pt_advisor_provider.dart';
import 'pt_advisor_card.dart';

/// Bài tư vấn đã nhận: các phần đánh số, lời nhắc khi thông số đã đổi và nút
/// sao chép.
class PtAdviceView extends ConsumerWidget {
  const PtAdviceView({super.key});

  /// Lượt vừa rồi đã tốn gì.
  static String? _charged(PtAdvice advice) {
    if (advice.coinCost > 0) return 'Đã trừ ${ptCoinText(advice.coinCost)} Xu';
    return switch (advice.chargeSource) {
      PtChargeSource.packCredit => 'Đã dùng 1 lượt Combo',
      PtChargeSource.membershipFree => 'Lượt miễn phí Hội viên',
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final advice = ref.watch(ptAdviceProvider.select((s) => s.advice));
    if (advice == null) return const SizedBox.shrink();
    // Đang chạy lại thì chưa cần nhắc "thông số đã đổi".
    final stale =
        !ref.watch(ptAdviceProvider.select((s) => s.running)) &&
        ref.read(ptAdviceProvider).isStale(ref.watch(ptAdviseHouseProvider));
    final note = [
      advice.isAi ? 'AI Kiến trúc sư không gian' : 'Bản hướng dẫn chuẩn hóa',
      ?_charged(advice),
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            note,
            textAlign: TextAlign.center,
            style: ptAdvisorBody(size: 11, color: HeritageColors.bronze),
          ),
          const SizedBox(height: 8),
          if (stale) ...[
            PtAdvisorCard(
              border: HeritageColors.crimson,
              child: Text(
                'Thông số nhà vừa thay đổi so với lần tư vấn trước. Hãy bấm '
                'nút trên để cập nhật gợi ý mới nhất.',
                style: ptAdvisorBody(color: HeritageColors.crimson),
              ),
            ),
            const SizedBox(height: 10),
          ],
          for (final section in advice.sections) ...[
            _Section(section),
            const SizedBox(height: 10),
          ],
          Text(
            'Lời khuyên dựa trên độ thoáng khí, ánh sáng tự nhiên và bài trí '
            'vật liệu thực tế — không dùng vật phẩm mê tín.',
            textAlign: TextAlign.center,
            style: ptAdvisorBody(size: 11, color: HeritageColors.inkMuted),
          ),
          const SizedBox(height: 10),
          HeritageCapsButton(
            label: 'Sao chép bài tư vấn',
            tone: HeritageTone.gold,
            expand: true,
            shrinkLabel: true,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: advice.adviceText));
              if (context.mounted) {
                showHeritageSnack(context, 'Đã sao chép bài tư vấn.');
              }
            },
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.section);

  final PtAdviceSection section;

  @override
  Widget build(BuildContext context) => PtAdvisorCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: HeritageColors.crimson,
                shape: BoxShape.circle,
              ),
              child: Text(
                section.number,
                textScaler: TextScaler.noScaling,
                style: HeritageText.sans(
                  size: 11,
                  weight: 700,
                  color: HeritageColors.onCrimson,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                section.title,
                style: HeritageText.serif(
                  size: 14,
                  color: HeritageColors.crimson,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          section.body,
          style: HeritageText.sans(
            size: 12.5,
            color: HeritageColors.ink,
            height: 1.6,
          ),
        ),
      ],
    ),
  );
}
