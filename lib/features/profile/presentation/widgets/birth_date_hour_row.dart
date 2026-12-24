import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/birth/birth_profile.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_birth_sheets.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../providers/profile_providers.dart';

/// Hàng "Ngày sinh (Dương lịch)" và "Giờ sinh (12 Canh)": chạm mở bảng chọn
/// bánh xe ngày (BS) và lưới 12 canh giờ (BS-03).
class BirthDateHourRow extends ConsumerWidget {
  const BirthDateHourRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (date, hour) = ref.watch(
      profileEditControllerProvider.select((s) => (s.date, s.hour)),
    );
    final controller = ref.read(profileEditControllerProvider.notifier);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _Labeled(
            label: 'Ngày sinh (Dương lịch)',
            child: HeritageFrame(
              style: HeritageFrameStyle.fieldTight,
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
              fillWidth: true,
              onTap: () async {
                final picked = await showBirthDateSheet(
                  context,
                  calendar: BirthCalendar.solar,
                  initial: date,
                );
                if (picked != null) controller.setDate(picked);
              },
              child: Text(
                date?.display ?? 'Chọn ngày',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HeritageText.sans(
                  size: 12,
                  weight: 700,
                  color: date == null
                      ? HeritageColors.inkMuted.withValues(alpha: .7)
                      : HeritageColors.ink,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Labeled(
            label: 'Giờ sinh (12 Canh)',
            child: HeritageFrame(
              // Cùng kiểu và lề với ô ngày để hai ô luôn cao bằng nhau.
              style: HeritageFrameStyle.fieldTight,
              padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
              fillWidth: true,
              onTap: () async {
                final picked = await showBirthHourSheet(
                  context,
                  selected: hour,
                );
                if (picked != null) controller.setHour(picked);
              },
              child: Row(
                children: [
                  Expanded(
                    // Nhãn gọn một dòng ("Mùi 13–15"); tên canh đầy đủ nằm trong
                    // bảng chọn, nên ô không bị giãn cao khi chọn giờ.
                    child: Text(
                      hour?.gridLabel ?? 'Chọn giờ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.sans(
                        size: 12,
                        weight: 700,
                        color: hour == null
                            ? HeritageColors.inkMuted.withValues(alpha: .7)
                            : HeritageColors.crimson,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_drop_down_rounded,
                    size: 18,
                    color: HeritageColors.crimson,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 6),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            maxLines: 1,
            style: HeritageText.sans(
              size: 11,
              weight: 700,
              color: HeritageColors.inkLabel,
            ),
          ),
        ),
      ),
      child,
    ],
  );
}
