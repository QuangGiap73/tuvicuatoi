import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/birth/birth_profile.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../providers/chart_form_providers.dart';
import 'chart_form_parts.dart';

/// "Giới tính (Âm Dương thuận lý)": Nam / Nữ.
class ChartGenderPicker extends ConsumerWidget {
  const ChartGenderPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gender = ref.watch(
      chartFormControllerProvider.select((s) => s.gender),
    );
    final controller = ref.read(chartFormControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ChartFieldLabel('GIỚI TÍNH (ÂM DƯƠNG THUẬN LÝ)'),
        Row(
          children: [
            for (final item in BirthGender.values) ...[
              if (item != BirthGender.values.first) const SizedBox(width: 8),
              Expanded(
                child: HeritageCapsButton(
                  label: item.shortLabel,
                  size: HeritageCapsSize.pill,
                  expand: true,
                  tone: item == gender
                      ? HeritageTone.crimson
                      : HeritageTone.gold,
                  onPressed: () => controller.setGender(item),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
