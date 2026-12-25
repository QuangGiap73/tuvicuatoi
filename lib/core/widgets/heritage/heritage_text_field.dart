import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/heritage_tokens.dart';
import 'heritage_frame.dart';

/// Ô nhập liệu v15: nhãn phía trên, khung vàng 56dp, icon đồng bên trái (tuỳ chọn),
/// lỗi hiện dưới khung. Dùng được trong [Form] như `TextFormField`.
class HeritageTextField extends FormField<String> {
  HeritageTextField({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    String? hint,
    Widget? labelTrailing,
    bool obscureText = false,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    Iterable<String>? autofillHints,
    TextCapitalization textCapitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    super.validator,
    super.autovalidateMode,
    super.key,
  }) : super(
         initialValue: controller.text,
         builder: (state) => _HeritageFieldBody(
           state: state,
           controller: controller,
           label: label,
           icon: icon,
           hint: hint,
           labelTrailing: labelTrailing,
           obscureText: obscureText,
           keyboardType: keyboardType,
           textInputAction: textInputAction,
           autofillHints: autofillHints,
           textCapitalization: textCapitalization,
           inputFormatters: inputFormatters,
           onChanged: onChanged,
           onSubmitted: onSubmitted,
         ),
       );
}

class _HeritageFieldBody extends StatefulWidget {
  const _HeritageFieldBody({
    required this.state,
    required this.controller,
    required this.label,
    required this.icon,
    required this.hint,
    required this.labelTrailing,
    required this.obscureText,
    required this.keyboardType,
    required this.textInputAction,
    required this.autofillHints,
    required this.textCapitalization,
    required this.inputFormatters,
    required this.onChanged,
    required this.onSubmitted,
  });

  final FormFieldState<String> state;
  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final String? hint;
  final Widget? labelTrailing;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<_HeritageFieldBody> createState() => _HeritageFieldBodyState();
}

class _HeritageFieldBodyState extends State<_HeritageFieldBody> {
  late bool _hidden = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    final error = widget.state.errorText;
    final inputStyle = HeritageText.sans(
      size: 13,
      weight: 600,
      color: HeritageColors.ink,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HeritageText.sans(
                    size: 11,
                    weight: 700,
                    color: HeritageColors.inkLabel,
                  ),
                ),
              ),
              ?widget.labelTrailing,
            ],
          ),
        ),
        // Kích thước chặt cả hai chiều biến ô thành ranh giới bố cục: focus hay gõ
        // phím làm InputDecorator đổi bố cục thì chỉ ô này tính lại, không lan lên
        // cả thẻ/trang chứa nó (kéo theo vẽ lại khung và bóng mờ).
        SizedBox(
          width: double.infinity,
          height: 56,
          child: HeritageFrame(
            style: HeritageFrameStyle.field,
            shadow: false,
            padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
            child: Center(
              child: Row(
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 18, color: HeritageColors.bronze),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: TextField(
                      controller: widget.controller,
                      obscureText: _hidden,
                      keyboardType: widget.keyboardType,
                      textInputAction: widget.textInputAction,
                      autofillHints: widget.autofillHints,
                      textCapitalization: widget.textCapitalization,
                      inputFormatters: widget.inputFormatters,
                      style: inputStyle,
                      cursorColor: HeritageColors.crimson,
                      cursorHeight: 16,
                      onSubmitted: widget.onSubmitted,
                      onChanged: (value) {
                        widget.state.didChange(value);
                        widget.onChanged?.call(value);
                      },
                      // Theme tối của ứng dụng tô nền ô nhập: tắt hẳn để khung
                      // vàng của v15 hiện nguyên vẹn.
                      decoration: InputDecoration(
                        isDense: true,
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        hintText: widget.hint,
                        hintStyle: inputStyle.copyWith(
                          fontWeight: FontWeight.w400,
                          color: HeritageColors.inkMuted.withValues(alpha: .7),
                        ),
                      ),
                    ),
                  ),
                  if (widget.obscureText)
                    IconButton(
                      onPressed: () => setState(() => _hidden = !_hidden),
                      tooltip: _hidden ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        _hidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                        color: HeritageColors.bronze,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 5),
            child: Text(
              error,
              style: HeritageText.sans(
                size: 10.5,
                weight: 600,
                color: const Color(0xFFB3261E),
              ),
            ),
          ),
      ],
    );
  }
}
