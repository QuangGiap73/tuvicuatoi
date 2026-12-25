import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';

/// Sáu ô số của mã OTP. Chỉ có MỘT ô nhập thật (ẩn) phía dưới nên dán mã, tự
/// điền từ Mail/SMS và xóa lùi đều hoạt động như một ô nhập bình thường; sáu
/// ô vuông chỉ vẽ lại từng ký tự. Chạm vào bất kỳ ô nào là mở bàn phím.
class OtpCodeField extends StatefulWidget {
  const OtpCodeField({required this.controller, this.length = 6, super.key});

  final TextEditingController controller;
  final int length;

  @override
  State<OtpCodeField> createState() => _OtpCodeFieldState();
}

class _OtpCodeFieldState extends State<OtpCodeField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    textField: true,
    label: 'Mã OTP ${widget.length} chữ số',
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _focus.requestFocus,
      child: Stack(
        children: [
          // Ô nhập thật: trong suốt, nằm dưới các ô vẽ.
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                enableInteractiveSelection: false,
                showCursor: false,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                decoration: const InputDecoration(
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: ListenableBuilder(
              listenable: Listenable.merge([widget.controller, _focus]),
              builder: (_, _) => _Boxes(
                text: widget.controller.text,
                length: widget.length,
                focused: _focus.hasFocus,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Boxes extends StatelessWidget {
  const _Boxes({
    required this.text,
    required this.length,
    required this.focused,
  });

  final String text;
  final int length;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final next = text.length.clamp(0, length - 1);
    return Row(
      children: [
        for (var i = 0; i < length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: AspectRatio(
              aspectRatio: 41.33 / 59,
              child: HeritageFrame(
                style: HeritageFrameStyle.field,
                shadow: false,
                padding: EdgeInsets.zero,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: focused && i == next
                        ? Border.all(color: HeritageColors.crimson, width: 1.5)
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      i < text.length ? text[i] : '',
                      style: HeritageText.serif(
                        size: 18,
                        weight: 700,
                        color: HeritageColors.crimson,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
