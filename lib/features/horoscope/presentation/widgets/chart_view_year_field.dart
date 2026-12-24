import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/birth/lunar_date.dart';
import '../providers/chart_form_providers.dart';
import 'chart_form_parts.dart';

/// "Năm xem Lưu Niên": chọn năm cần xem hạn bằng hai nút ‹ ›.
class ChartViewYearField extends ConsumerWidget {
  const ChartViewYearField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (year, birthYear) = ref.watch(
      chartFormControllerProvider.select((s) => (s.viewYear, s.lunarBirthYear)),
    );
    final controller = ref.read(chartFormControllerProvider.notifier);
    final age = birthYear == null ? null : year - birthYear + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ChartFieldLabel('NĂM XEM LƯU NIÊN'),
        ChartFieldTile(
          title: '$year (${LunarDate.canChiOfYear(year)})',
          subtitle: [
            if (age != null) '$age tuổi âm',
            'An Lưu Thái Tuế, Lưu Lộc Tồn & Tiểu Hạn',
          ].join(' · '),
          subtitleLines: 2,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChartChevronTile(
                forward: false,
                tooltip: 'Năm trước',
                enabled: birthYear == null || year > birthYear,
                onTap: () => controller.shiftViewYear(-1),
              ),
              const SizedBox(width: 6),
              ChartChevronTile(
                forward: true,
                tooltip: 'Năm sau',
                enabled: true,
                onTap: () => controller.shiftViewYear(1),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
