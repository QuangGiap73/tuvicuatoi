import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_background.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../domain/faq_items.dart';
import 'support_contact_section.dart';

/// Tab "Câu Hỏi FAQ": tiêu đề, danh sách hỏi đáp mở/đóng, rồi các cách liên hệ.
///
/// Chỉ một câu được mở tại một thời điểm; trạng thái mở nằm trong State của
/// widget này nên bấm mở/đóng chỉ dựng lại phần danh sách.
class SupportFaqView extends StatefulWidget {
  const SupportFaqView({super.key});

  @override
  State<SupportFaqView> createState() => _SupportFaqViewState();
}

class _SupportFaqViewState extends State<SupportFaqView> {
  int? _open = 0;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
    children: [
      const Center(child: HeritageSectionTitle('GIẢI ĐÁP THƯỜNG GẶP')),
      const SizedBox(height: 14),
      for (var i = 0; i < faqItems.length; i++) ...[
        _FaqTile(
          item: faqItems[i],
          open: _open == i,
          onTap: () => setState(() => _open = _open == i ? null : i),
        ),
        const SizedBox(height: 10),
      ],
      const SizedBox(height: 8),
      const SupportContactSection(),
    ],
  );
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.item, required this.open, required this.onTap});

  final FaqItem item;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Semantics(
      button: true,
      expanded: open,
      child: HeritageFrame(
        style: HeritageFrameStyle.cardCompact,
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(20, 16, 18, 16),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.question,
                    style: HeritageText.serif(
                      size: 13,
                      weight: 700,
                      color: HeritageColors.crimson,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Icon(
                  open
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: HeritageColors.bronze,
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: open
                  ? Padding(
                      padding: const EdgeInsets.only(top: 10, right: 18),
                      child: Text(
                        item.answer,
                        style: HeritageText.sans(
                          size: 11.5,
                          color: HeritageColors.inkLabel,
                          height: 1.6,
                        ),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    ),
  );
}
