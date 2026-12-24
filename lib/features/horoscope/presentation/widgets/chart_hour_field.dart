import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/heritage/heritage_birth_sheets.dart';
import '../providers/chart_form_providers.dart';
import 'chart_form_parts.dart';

/// Ô "Giờ sinh": chạm mở lưới 12 canh giờ (BS-03).
class ChartHourField extends ConsumerWidget {
  const ChartHourField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hour = ref.watch(chartFormControllerProvider.select((s) => s.hour));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ChartFieldLabel('GIỜ SINH (GỘP GIỜ TÝ 23:00–00:59)'),
        ChartFieldTile(
          title: hour?.label ?? 'Chọn giờ sinh',
          subtitle: 'Chạm để chọn 12 Địa Chi',
          isPlaceholder: hour == null,
          trailing: const ChartPillTag('12 Chi'),
          onTap: () async {
            final picked = await showBirthHourSheet(context, selected: hour);
            if (picked != null) {
              ref.read(chartFormControllerProvider.notifier).setHour(picked);
            }
          },
        ),
      ],
    );
  }
}
