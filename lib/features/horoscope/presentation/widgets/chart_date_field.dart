import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/birth/birth_profile.dart';
import '../../../../core/birth/lunar_date.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_birth_sheets.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_controls.dart';
import '../providers/chart_form_providers.dart';
import '../state/chart_form_state.dart';
import 'chart_form_parts.dart';

/// Ô "Ngày / tháng / năm sinh" kèm dòng quy đổi sang lịch còn lại.
class ChartDateField extends ConsumerWidget {
  const ChartDateField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Chỉ chuỗi hiển thị được theo dõi, nên gõ tên không làm ô này dựng lại.
    final (title, subtitle, placeholder) = ref.watch(
      chartFormControllerProvider.select(_texts),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ChartFieldLabel('NGÀY / THÁNG / NĂM SINH'),
        ChartFieldTile(
          title: title,
          subtitle: subtitle,
          isPlaceholder: placeholder,
          trailing: const Icon(
            Icons.calendar_month_outlined,
            size: 20,
            color: HeritageColors.crimson,
          ),
          onTap: () => _pick(context, ref),
        ),
      ],
    );
  }

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final state = ref.read(chartFormControllerProvider);
    final picked = await showBirthDateSheet(
      context,
      calendar: state.calendar,
      initial: state.date,
    );
    if (picked != null) {
      ref.read(chartFormControllerProvider.notifier).setDate(picked);
    }
  }

  static (String, String, bool) _texts(ChartFormState s) {
    final date = s.date;
    if (date == null) {
      return ('Chọn ngày sinh', 'Chạm để mở bánh xe chọn ngày', true);
    }
    final conversion = s.conversion;
    final lunar = s.calendar == BirthCalendar.lunar;
    final title = lunar
        ? '${_two(date.day)} / ${_two(date.month)} / '
              '${LunarDate.canChiOfYear(date.year)}'
        : date.toString();
    if (conversion == null) {
      return (title, 'Ngày này không tồn tại, hãy chọn lại', false);
    }
    return (
      title,
      lunar
          ? 'Quy đổi Dương lịch: ${conversion.solar.display}'
          : 'Quy đổi Âm lịch: ${conversion.lunarLabel}',
      false,
    );
  }

  static String _two(int value) => value.toString().padLeft(2, '0');
}

/// Thanh "Dương Lịch / Âm Lịch" và ô "Tháng nhuận" (chỉ hiện khi chọn Âm lịch).
class ChartCalendarSwitch extends ConsumerWidget {
  const ChartCalendarSwitch({super.key});

  static const _labels = {
    BirthCalendar.solar: 'Dương Lịch',
    BirthCalendar.lunar: 'Âm Lịch',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (calendar, isLeap) = ref.watch(
      chartFormControllerProvider.select((s) => (s.calendar, s.isLeap)),
    );
    final controller = ref.read(chartFormControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (final item in BirthCalendar.values) ...[
              if (item != BirthCalendar.values.first) const SizedBox(width: 8),
              Expanded(
                child: HeritageCapsButton(
                  label: _labels[item]!,
                  size: HeritageCapsSize.pill,
                  expand: true,
                  tone: item == calendar
                      ? HeritageTone.crimson
                      : HeritageTone.gold,
                  onPressed: () => controller.setCalendar(item),
                ),
              ),
            ],
          ],
        ),
        if (calendar == BirthCalendar.lunar)
          Row(
            children: [
              HeritageCheckbox(
                value: isLeap,
                label: 'Tháng nhuận',
                onChanged: controller.setLeap,
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => controller.setLeap(!isLeap),
                  child: Text(
                    'Tháng nhuận',
                    style: HeritageText.sans(
                      size: 12,
                      weight: 600,
                      color: HeritageColors.inkLabel,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
