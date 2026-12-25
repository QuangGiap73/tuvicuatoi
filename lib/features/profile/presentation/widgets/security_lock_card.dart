import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_controls.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';

/// Thẻ "Khóa Nhật Ký Bằng FaceID" của SH-07. Khóa sinh trắc và Nhật Ký Giấc Mơ
/// chưa có trong ứng dụng nên công tắc luôn tắt, làm mờ và báo "Sắp có": thẻ
/// không hứa bảo vệ điều gì mà ứng dụng chưa làm.
class SecurityLockCard extends StatelessWidget {
  const SecurityLockCard({super.key});

  static const _title = 'Khóa Nhật Ký Bằng FaceID';

  @override
  Widget build(BuildContext context) => HeritageFrame(
    fillWidth: true,
    padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
    child: Column(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showComingSoon(context, _title),
          child: Opacity(
            opacity: .6,
            child: IgnorePointer(
              child: Row(
                children: [
                  const HeritageIconBadge(
                    icon: Icons.shield_outlined,
                    light: true,
                    size: 38,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _title,
                          style: HeritageText.serif(
                            size: 13.5,
                            weight: 700,
                            color: HeritageColors.crimson,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Bảo vệ Nhật Ký Giấc Mơ bằng sinh trắc học của máy.',
                          style: HeritageText.sans(
                            size: 11,
                            color: HeritageColors.inkMuted,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  HeritageSwitch(
                    value: false,
                    label: _title,
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        HeritageFrame(
          style: HeritageFrameStyle.field,
          shadow: false,
          fillWidth: true,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 15,
                color: HeritageColors.bronze,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Sắp có, sẽ ra mắt cùng Nhật Ký Giấc Mơ.',
                  style: HeritageText.sans(
                    size: 10.5,
                    color: HeritageColors.inkLabel,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
