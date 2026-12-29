import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/kd_question_hints.dart';
import '../../providers/kd_cast_provider.dart';

/// Gợi ý đặt câu hỏi dưới ô "Niệm sự cần hỏi": ba ý nên có, ví dụ nên / tránh
/// và câu hỏi mẫu (chạm để điền). **Gập sẵn** để nút gieo luôn nằm trong tầm
/// mắt trên màn nhỏ; bấm "Gợi ý cách hỏi" để mở, chọn câu mẫu thì tự gập lại.
class KdQuestionHints extends ConsumerStatefulWidget {
  const KdQuestionHints({super.key});

  @override
  ConsumerState<KdQuestionHints> createState() => _KdQuestionHintsState();
}

class _KdQuestionHintsState extends ConsumerState<KdQuestionHints> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final open = _open;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Toggle(open: open, onTap: () => setState(() => _open = !open)),
        if (open) ...[
          const SizedBox(height: 4),
          const _Steps(),
          const SizedBox(height: 12),
          const _DoDont(
            icon: Icons.close_rounded,
            color: HeritageColors.ritualDanger,
            lead: 'Tránh:',
            body: KdQuestionGuide.avoid,
          ),
          const SizedBox(height: 8),
          const _DoDont(
            icon: Icons.check_rounded,
            color: HeritageColors.ritualMint,
            lead: 'Nên:',
            body: KdQuestionGuide.prefer,
          ),
          const SizedBox(height: 12),
          const _Label('CÂU HỎI MẪU · CHẠM ĐỂ ĐIỀN'),
          const SizedBox(height: 8),
          for (final q in KdQuestionGuide.samples)
            _Sample(
              text: q,
              onTap: () {
                ref.read(kdCastProvider.notifier).setQuestion(q);
                setState(() => _open = false);
              },
            ),
        ],
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.open, required this.onTap});

  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    expanded: open,
    label: 'Gợi ý cách hỏi',
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            const Icon(
              Icons.lightbulb_outline_rounded,
              size: 18,
              color: HeritageColors.ritualGoldSoft,
            ),
            const SizedBox(width: 8),
            const Expanded(child: _Label('GỢI Ý CÁCH HỎI')),
            Icon(
              open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              color: HeritageColors.ritualGoldSoft,
            ),
          ],
        ),
      ),
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: HeritageText.sans(
      size: 11,
      weight: 700,
      color: HeritageColors.ritualGoldSoft,
      letterSpacing: 1,
    ),
  );
}

class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (var i = 0; i < KdQuestionGuide.steps.length; i++)
        _StepChip(number: i + 1, text: KdQuestionGuide.steps[i]),
    ],
  );
}

class _StepChip extends StatelessWidget {
  const _StepChip({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(5, 5, 12, 5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(999),
      border: Border.all(
        color: HeritageColors.ritualGold.withValues(alpha: .5),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: HeritageColors.ritualGold,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$number',
            style: HeritageText.sans(
              size: 11,
              weight: 700,
              color: HeritageColors.ritualTop,
            ),
          ),
        ),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            text,
            style: HeritageText.sans(
              size: 11,
              color: HeritageColors.ritualTitle,
            ),
          ),
        ),
      ],
    ),
  );
}

class _DoDont extends StatelessWidget {
  const _DoDont({
    required this.icon,
    required this.color,
    required this.lead,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String lead;
  final String body;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Icon(icon, size: 18, color: color),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$lead ',
                style: HeritageText.sans(size: 11, weight: 700, color: color),
              ),
              TextSpan(
                text: body,
                style: HeritageText.sans(
                  size: 11,
                  color: HeritageColors.ritualText,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _Sample extends StatelessWidget {
  const _Sample({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Dùng câu hỏi mẫu: $text',
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: HeritageColors.ritualGold.withValues(alpha: .35),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: HeritageText.sans(
                  size: 11,
                  color: HeritageColors.ritualTitle,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.north_west_rounded,
              size: 18,
              color: HeritageColors.ritualGold,
            ),
          ],
        ),
      ),
    ),
  );
}
