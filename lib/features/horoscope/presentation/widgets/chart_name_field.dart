import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/heritage/heritage_text_field.dart';
import '../providers/chart_form_providers.dart';

/// Ô "Họ và tên đương số". Chữ gõ đẩy lên state từng phím; khi đổi chip
/// (Tôi ↔ Người thân) state đổi tên thì ô được cập nhật theo.
class ChartNameField extends ConsumerStatefulWidget {
  const ChartNameField({super.key});

  @override
  ConsumerState<ChartNameField> createState() => _ChartNameFieldState();
}

class _ChartNameFieldState extends ConsumerState<ChartNameField> {
  late final TextEditingController _controller = TextEditingController(
    text: ref.read(chartFormControllerProvider).fullName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(chartFormControllerProvider.select((s) => s.fullName), (
      _,
      name,
    ) {
      if (name != _controller.text) _controller.text = name;
    });
    return HeritageTextField(
      controller: _controller,
      label: 'HỌ VÀ TÊN ĐƯƠNG SỐ',
      icon: Icons.person_outline_rounded,
      hint: 'Nguyễn Văn A',
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      inputFormatters: [LengthLimitingTextInputFormatter(100)],
      onChanged: ref.read(chartFormControllerProvider.notifier).setFullName,
    );
  }
}
