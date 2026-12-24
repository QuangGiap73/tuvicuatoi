import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../providers/chart_form_providers.dart';

/// Lỗi của form và nút "AN SAO LẬP LÁ SỐ".
class ChartSubmitArea extends ConsumerWidget {
  const ChartSubmitArea({required this.onSubmit, super.key});

  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(
      chartFormControllerProvider.select((s) => s.errorMessage),
    );
    final generating = ref.watch(
      chartGenerationControllerProvider.select((s) => s.isGenerating),
    );
    return Column(
      children: [
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 11,
                weight: 600,
                color: const Color(0xFFB3261E),
              ),
            ),
          ),
        HeritageCapsButton(
          label: generating ? 'ĐANG AN SAO…' : 'AN SAO LẬP LÁ SỐ',
          leading: generating ? null : Icons.auto_awesome_rounded,
          expand: true,
          fontSize: 12.5,
          letterSpacing: .6,
          onPressed: generating ? null : onSubmit,
        ),
      ],
    );
  }
}
