import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_background.dart';
import '../../../../core/widgets/heritage/heritage_controls.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import 'onboarding_options.dart';
import 'onboarding_step_header.dart';

class OnboardingRemindersStep extends StatelessWidget {
  const OnboardingRemindersStep({
    required this.reminders,
    required this.onToggle,
    super.key,
  });

  final Set<OnboardingReminder> reminders;
  final ValueChanged<OnboardingReminder> onToggle;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const OnboardingStepHeader(
        eyebrow: 'BƯỚC 3 · AN YÊN MỖI NGÀY',
        title: 'Nhịp Đồng Hành Hằng Ngày',
        subtitle:
            'Nhắc nhẹ nhàng đúng khung giờ vàng — bạn có thể tùy chỉnh '
            'bất cứ lúc nào.',
      ),
      const SizedBox(height: 18),
      const HeritageSectionTitle('KHUNG GIỜ NHẮC NHỞ'),
      const SizedBox(height: 14),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Column(
          children: [
            for (final item in OnboardingReminder.values) ...[
              HeritageFrame(
                style: HeritageFrameStyle.cardCompact,
                padding: const EdgeInsets.fromLTRB(19, 18, 19, 18),
                child: Row(
                  children: [
                    HeritageIconBadge(icon: item.icon, light: item.light),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.title,
                            maxLines: 2,
                            style: HeritageText.serif(size: 13),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.subtitle,
                            style: HeritageText.sans(
                              size: 11,
                              color: HeritageColors.inkMuted,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    HeritageSwitch(
                      label: item.title,
                      value: reminders.contains(item),
                      onChanged: (_) => onToggle(item),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            HeritageFrame(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shield_outlined,
                    size: 15,
                    color: HeritageColors.crimson,
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      'Quyền riêng tư chuẩn NĐ13 · Không quảng cáo làm phiền',
                      textAlign: TextAlign.center,
                      style: HeritageText.sans(
                        size: 11,
                        weight: 600,
                        color: HeritageColors.crimson,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
    ],
  );
}
