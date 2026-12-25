import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../../../core/widgets/heritage/heritage_text_field.dart';
import '../../../domain/palm_history_format.dart';

/// Bảng đổi tên một lần quét; trả tên mới (đã cắt khoảng trắng) hoặc `null`
/// khi người dùng đóng bảng.
Future<String?> showPalmRenameSheet(BuildContext context, String current) =>
    showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RenameSheet(current: current),
    );

class _RenameSheet extends StatefulWidget {
  const _RenameSheet({required this.current});

  final String current;

  @override
  State<_RenameSheet> createState() => _RenameSheetState();
}

class _RenameSheetState extends State<_RenameSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Hãy nhập tên cho lần quét.';
    if (text.length > palmTitleMaxLength) {
      return 'Tên tối đa $palmTitleMaxLength ký tự.';
    }
    return null;
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    // Đẩy bảng lên trên bàn phím.
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: HeritageSheetFrame(
      title: 'Đổi tên lần quét',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HeritageTextField(
              controller: _controller,
              label: 'Tên lần quét',
              hint: 'VD: Tay trái của tôi',
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.sentences,
              validator: _validate,
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 6),
            Text(
              'Chỉ bạn thấy tên này.',
              style: HeritageText.sans(
                size: 11,
                color: HeritageColors.inkLabel,
              ),
            ),
            const SizedBox(height: 14),
            HeritageCapsButton(
              label: 'Lưu tên',
              size: HeritageCapsSize.button,
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    ),
  );
}
