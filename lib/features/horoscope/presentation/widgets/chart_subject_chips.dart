import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../providers/chart_form_providers.dart';
import '../state/chart_form_state.dart';

/// Chip "Thông tin của tôi" / "Người thân".
class ChartSubjectChips extends ConsumerWidget {
  const ChartSubjectChips({super.key});

  static const _labels = {
    ChartSubject.self: 'Thông tin của tôi',
    ChartSubject.relative: 'Người thân',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subject = ref.watch(
      chartFormControllerProvider.select((s) => s.subject),
    );
    final controller = ref.read(chartFormControllerProvider.notifier);
    return Row(
      children: [
        for (final item in ChartSubject.values) ...[
          if (item != ChartSubject.values.first) const SizedBox(width: 8),
          Expanded(
            child: HeritageCapsButton(
              label: _labels[item]!,
              size: HeritageCapsSize.pill,
              expand: true,
              fontSize: 10.5,
              horizontalPadding: 12,
              tone: item == subject ? HeritageTone.crimson : HeritageTone.gold,
              onPressed: () => controller.setSubject(item),
            ),
          ),
        ],
      ],
    );
  }
}
