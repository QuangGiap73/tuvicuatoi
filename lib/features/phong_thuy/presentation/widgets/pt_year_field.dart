import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/heritage_tokens.dart';

/// Ô nhập năm: khung trơn bo góc, số căn trái. Chạm vào là chọn cả số để gõ
/// đè; giá trị hợp lệ áp dụng ngay, giá trị ngoài khoảng báo lỗi dưới ô và
/// không đổi hồ sơ. Rời ô thì chữ trả về giá trị đang dùng.
class PtYearField extends StatefulWidget {
  const PtYearField({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.hint,
    super.key,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  /// Dòng chữ nhỏ dưới ô (vd. "Vận 8"); bị thay bằng lỗi khi nhập sai.
  final String? hint;

  @override
  State<PtYearField> createState() => _PtYearFieldState();
}

class _PtYearFieldState extends State<PtYearField> {
  late final _controller = TextEditingController(text: '${widget.value}');
  final _focus = FocusNode();
  String? _error;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) {
        setState(() => _error = null);
        _controller.text = '${widget.value}';
      }
    });
  }

  @override
  void didUpdateWidget(PtYearField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus && old.value != widget.value) {
      _controller.text = '${widget.value}';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _typed(String text) {
    final year = int.tryParse(text);
    if (year == null || text.length < 4) {
      // Đang gõ dở: chưa báo lỗi, chưa áp dụng.
      setState(() => _error = null);
      return;
    }
    if (year < widget.min || year > widget.max) {
      setState(() => _error = 'Nhập năm từ ${widget.min} đến ${widget.max}');
      return;
    }
    setState(() => _error = null);
    widget.onChanged(year);
  }

  @override
  Widget build(BuildContext context) {
    final note = _error ?? widget.hint;
    final labelStyle = HeritageText.sans(
      size: 13,
      weight: 700,
      color: HeritageColors.ink,
      height: 1.25,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          // Cao đúng một dòng dù nhãn co lại ở ô hẹp, để hai ô thẳng hàng.
          child: SizedBox(
            width: double.infinity,
            height:
                MediaQuery.textScalerOf(context).scale(labelStyle.fontSize!) *
                labelStyle.height!,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(widget.label, maxLines: 1, style: labelStyle),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: HeritageColors.silkIvory,
            border: Border.all(
              color: _error == null
                  ? HeritageColors.gold
                  : HeritageColors.crimson,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            maxLength: 4,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: _typed,
            onTap: () => _controller.selection = TextSelection(
              baseOffset: 0,
              extentOffset: _controller.text.length,
            ),
            style: HeritageText.sans(size: 15, weight: 500),
            decoration: const InputDecoration(
              isDense: true,
              counterText: '',
              // Theme tối của app tô nền mọi ô nhập; ô này lấy nền trắng ngà
              // của khung bên ngoài.
              filled: false,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 4),
            child: Text(
              note,
              style: HeritageText.sans(
                size: 11,
                color: _error == null
                    ? HeritageColors.inkMuted
                    : HeritageColors.crimson,
              ),
            ),
          ),
      ],
    );
  }
}
