import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/palm_reading.dart';
import 'palm_section_card.dart';

/// Các gò trên lòng bàn tay (Kim Tinh, Hỏa Tinh...) và cách tu dưỡng.
class PalmMountsSection extends StatelessWidget {
  const PalmMountsSection({required this.mounts, super.key});

  final List<PalmMount> mounts;

  @override
  Widget build(BuildContext context) => PalmSection(
    title: 'Các Gò Trên Bàn Tay',
    child: Column(
      children: [
        for (final mount in mounts) ...[
          PalmItemCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hành nằm trên tên gò (nhãn nhỏ) thay vì chen bên phải: tên gò
                // dài vẫn có đủ chiều ngang để xuống dòng gọn.
                if (mount.element.isNotEmpty) ...[
                  Text(
                    'HÀNH ${mount.element.toUpperCase()}',
                    style: palmLabelStyle(),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(mount.name, style: palmTitleStyle()),
                if (mount.meaning.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(mount.meaning, style: palmBodyStyle()),
                ],
                if (mount.cultivation.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text.rich(
                    TextSpan(
                      style: palmBodyStyle(),
                      children: [
                        TextSpan(
                          text: 'Tu dưỡng: ',
                          style: palmBodyStyle().copyWith(
                            fontWeight: FontWeight.w700,
                            color: HeritageColors.ink,
                          ),
                        ),
                        TextSpan(text: mount.cultivation),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (mount != mounts.last) const SizedBox(height: 10),
        ],
      ],
    ),
  );
}
