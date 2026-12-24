import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';

/// Tiêu đề màn Sổ Mệnh & Cố Vấn AI + nút "+ Lập mới".
class SoMenhHeader extends StatelessWidget {
  const SoMenhHeader({super.key});

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sổ Mệnh & Cố Vấn AI',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HeritageText.serif(size: 18, height: 1.2),
            ),
            const SizedBox(height: 3),
            Text(
              'Lưu trữ trọn đời 5 trụ cột · Đồng bộ tài khoản',
              style: HeritageText.sans(
                size: 11,
                weight: 400,
                color: HeritageColors.inkMuted,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 10),
      HeritageCapsButton(
        label: '+ Lập mới',
        size: HeritageCapsSize.pill,
        fontSize: 10.5,
        horizontalPadding: 16,
        onPressed: () => context.push(AppRoute.createChart),
      ),
    ],
  );
}
