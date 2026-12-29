import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/birth/lunar_date.dart';
import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../domain/kd_coin_toss.dart';
import '../../../domain/kd_interpretation.dart';
import '../../providers/kd_cast_provider.dart';
import 'kd_question_hints.dart';

/// "Niệm sự cần hỏi": ô nhập điều đang cân nhắc. Tùy chọn khi gieo; cần để
/// luận giải hoặc lưu sổ (3–500 ký tự).
class KdQuestionCard extends ConsumerStatefulWidget {
  const KdQuestionCard({super.key});

  @override
  ConsumerState<KdQuestionCard> createState() => _KdQuestionCardState();
}

class _KdQuestionCardState extends ConsumerState<KdQuestionCard> {
  late final TextEditingController _controller;

  // Ngày âm tính một lần khi mở, không tính lại mỗi lần dựng (mỗi phím gõ).
  late final String _stamp;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: ref.read(kdCastProvider).question,
    );
    final now = ref.read(kdClockProvider)();
    _stamp = 'Giờ ${kdHourBranch(now)} · ${LunarDate.fromSolar(now).short} ÂL';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Gieo xong, quay lại gieo mới: nháp bị xóa thì ô nhập cũng sạch.
    ref.listen(kdCastProvider.select((s) => s.question), (_, question) {
      if (question != _controller.text) _controller.text = question;
    });
    return HeritageDarkPanel(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'NIỆM SỰ CẦN HỎI',
                    style: HeritageText.sans(
                      size: 12,
                      weight: 700,
                      color: HeritageColors.ritualGoldSoft,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                ValueListenableBuilder(
                  valueListenable: _controller,
                  builder: (_, value, _) => Text(
                    '${value.text.characters.length}/$kdQuestionMax',
                    style: HeritageText.sans(
                      size: 11,
                      color: HeritageColors.ritualText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              minLines: 2,
              maxLines: 4,
              maxLength: kdQuestionMax,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              textInputAction: TextInputAction.newline,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              cursorColor: HeritageColors.ritualGold,
              style: HeritageText.sans(
                size: 14,
                color: HeritageColors.ritualTitle,
                height: 1.45,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 4),
                counterText: '',
                hintText: 'Nhập điều bạn đang cân nhắc…',
                hintStyle: HeritageText.sans(
                  size: 14,
                  color: HeritageColors.ritualText.withValues(alpha: .55),
                  height: 1.45,
                ),
              ),
              onChanged: ref.read(kdCastProvider.notifier).setQuestion,
            ),
            const Divider(height: 10, color: Color(0x33D4AF37)),
            const KdQuestionHints(),
            const Divider(height: 14, color: Color(0x33D4AF37)),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 2,
              children: [_Hint(_stamp), const _Hint('Một việc, một lần gieo')],
            ),
          ],
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: HeritageText.sans(size: 11, color: HeritageColors.ritualText),
  );
}
