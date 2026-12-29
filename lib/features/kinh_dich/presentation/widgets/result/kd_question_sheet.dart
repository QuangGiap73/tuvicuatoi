import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../domain/kd_interpretation.dart';

/// Bảng nhập câu hỏi khi luận giải hoặc lưu sổ mà chưa có câu hỏi hợp lệ
/// (3–500 ký tự). Trả câu hỏi đã cắt khoảng trắng, hoặc `null` nếu bỏ qua.
Future<String?> showKdQuestionSheet(
  BuildContext context, {
  String initial = '',
  String reason = 'Luận giải và lưu sổ cần biết bạn đang hỏi điều gì.',
}) => showModalBottomSheet<String>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (_) => _QuestionSheet(initial: initial, reason: reason),
);

class _QuestionSheet extends StatefulWidget {
  const _QuestionSheet({required this.initial, required this.reason});

  final String initial;
  final String reason;

  @override
  State<_QuestionSheet> createState() => _QuestionSheetState();
}

class _QuestionSheetState extends State<_QuestionSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedPadding(
    duration: const Duration(milliseconds: 120),
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: HeritageSheetFrame(
      title: 'Điều bạn đang hỏi',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.reason,
            style: HeritageText.sans(
              size: 12.5,
              color: HeritageColors.inkLabel,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          HeritageFrame(
            style: HeritageFrameStyle.field,
            fillWidth: true,
            shadow: false,
            child: TextField(
              controller: _controller,
              autofocus: true,
              minLines: 2,
              maxLines: 5,
              maxLength: kdQuestionMax,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              textCapitalization: TextCapitalization.sentences,
              cursorColor: HeritageColors.crimson,
              style: HeritageText.sans(size: 14, height: 1.45),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                counterText: '',
                hintText: 'Ví dụ: Tôi có nên nhận lời mời làm việc mới?',
                hintStyle: HeritageText.sans(
                  size: 14,
                  color: HeritageColors.inkMuted,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ValueListenableBuilder(
            valueListenable: _controller,
            builder: (context, value, _) {
              final valid = kdIsValidQuestion(value.text);
              return HeritageCapsButton(
                label: valid ? 'Tiếp tục' : 'Nhập ít nhất $kdQuestionMin ký tự',
                expand: true,
                onPressed: valid
                    ? () => Navigator.of(context).pop(value.text.trim())
                    : null,
              );
            },
          ),
        ],
      ),
    ),
  );
}
