import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../domain/interpretation_models.dart';
import '../../controllers/interpretation_controller.dart';
import 'reader_palette.dart';

/// Công tắc Bản Tinh Gọn ↔ Bản Chuyên Sâu. Mua một mục mở được cả hai bản
/// nên đổi chế độ chỉ đổi cách diễn đạt, không đòi thanh toán lại.
class ReaderModeSwitch extends ConsumerWidget {
  const ReaderModeSwitch({required this.palette, super.key});

  final ReaderPalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(
      interpretationControllerProvider.select((s) => s.mode),
    );
    Widget pill(InterpretationMode value, String label) => Expanded(
      child: Semantics(
        selected: mode == value,
        child: HeritageCapsButton(
          label: label,
          expand: true,
          size: HeritageCapsSize.pill,
          fontSize: 10.5,
          horizontalPadding: 10,
          tone: mode == value ? HeritageTone.crimson : palette.idleTone,
          onPressed: () => ref
              .read(interpretationControllerProvider.notifier)
              .changeMode(value),
        ),
      ),
    );
    return Row(
      children: [
        pill(InterpretationMode.everyday, 'Bản Tinh Gọn'),
        const SizedBox(width: 10),
        pill(InterpretationMode.deep, 'Bản Chuyên Sâu'),
      ],
    );
  }
}
