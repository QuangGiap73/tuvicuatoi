import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_format.dart';

/// Ô nhập độ: gõ xong bấm Xong hoặc rời ô thì áp dụng; số không hợp lệ thì trả
/// lại số đang có. [liveCommit] áp dụng ngay khi đang gõ, cho chỗ có nút "Chốt"
/// ngay cạnh (bấm nút không làm ô mất tiêu điểm).
class PtDegreeField extends StatefulWidget {
  const PtDegreeField({
    required this.deg,
    required this.onChanged,
    this.liveCommit = false,
    this.width = 68,
    super.key,
  });

  final double deg;
  final ValueChanged<double> onChanged;
  final bool liveCommit;
  final double width;

  @override
  State<PtDegreeField> createState() => _PtDegreeFieldState();
}

class _PtDegreeFieldState extends State<PtDegreeField> {
  late final _controller = TextEditingController(text: ptFormatDeg(widget.deg));
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _commit();
    });
  }

  @override
  void didUpdateWidget(PtDegreeField old) {
    super.didUpdateWidget(old);
    // Đang gõ thì không ghi đè; kéo la bàn thì cập nhật chữ.
    if (!_focus.hasFocus && old.deg != widget.deg) {
      _controller.text = ptFormatDeg(widget.deg);
    }
  }

  void _commit() {
    final v = ptParseDeg(_controller.text);
    // [liveCommit] đã áp dụng ngay lúc gõ: rời ô chỉ viết lại cho đúng dạng.
    // Ghi lại lúc này sẽ lấn sang phòng vừa chuyển tới.
    if (v == null || widget.liveCommit) {
      _controller.text = ptFormatDeg(widget.deg);
    } else {
      widget.onChanged(v);
      _controller.text = ptFormatDeg(v);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    child: Semantics(
      label: 'Độ la bàn',
      textField: true,
      child: TextField(
        controller: _controller,
        focusNode: _focus,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.done,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
        ],
        onChanged: widget.liveCommit
            ? (text) {
                final v = ptParseDeg(text);
                if (v != null) widget.onChanged(v);
              }
            : null,
        onSubmitted: (_) => _commit(),
        textAlign: TextAlign.center,
        style: HeritageText.sans(size: 14, weight: 700),
        decoration: InputDecoration(
          isDense: true,
          suffixText: '°',
          suffixStyle: HeritageText.sans(size: 14, weight: 700),
          filled: true,
          fillColor: HeritageColors.silkIvory,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: HeritageColors.gold),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: HeritageColors.gold),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: HeritageColors.crimson,
              width: 1.5,
            ),
          ),
        ),
      ),
    ),
  );
}
