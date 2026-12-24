import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/birth/birth_profile.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../providers/profile_providers.dart';

/// "Giới tính bản mệnh": hai nút "Nam · Dương Nam" / "Nữ · Dương Nữ". Phần
/// Âm/Dương theo Can của năm sinh nên đổi khi người dùng đổi ngày sinh.
class BirthGenderPicker extends ConsumerWidget {
  const BirthGenderPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (date, gender) = ref.watch(
      profileEditControllerProvider.select((s) => (s.date, s.gender)),
    );
    final controller = ref.read(profileEditControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'Giới tính bản mệnh',
            style: HeritageText.sans(
              size: 11,
              weight: 700,
              color: HeritageColors.inkLabel,
            ),
          ),
        ),
        Row(
          children: [
            for (final item in BirthGender.values) ...[
              if (item != BirthGender.values.first) const SizedBox(width: 8),
              Expanded(
                child: HeritageCapsButton(
                  label: _label(item, date),
                  size: HeritageCapsSize.pill,
                  expand: true,
                  fontSize: 10.5,
                  horizontalPadding: 14,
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

  static String _label(BirthGender gender, BirthDate? date) {
    if (date == null) return gender.shortLabel;
    final polarity = BirthSummary.fromSolarDate(date, gender).polarity;
    return '${gender.shortLabel} · $polarity';
  }
}
