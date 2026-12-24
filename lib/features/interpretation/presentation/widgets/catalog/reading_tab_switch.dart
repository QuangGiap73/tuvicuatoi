import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_router.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';

/// Hai nút chuyển liền TV-02 ↔ TV-03: "Thiên Bàn 12 Cung" (quay về lá số) và
/// "Luận Giải 35 Mục" (đang xem).
class ReadingTabSwitch extends StatelessWidget {
  const ReadingTabSwitch({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: HeritageCapsButton(
          label: 'Thiên Bàn 12 Cung',
          expand: true,
          size: HeritageCapsSize.pill,
          fontSize: 10.5,
          horizontalPadding: 10,
          tone: HeritageTone.gold,
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoute.horoscope),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Semantics(
          selected: true,
          child: const HeritageCapsButton(
            label: 'Luận Giải 35 Mục',
            expand: true,
            size: HeritageCapsSize.pill,
            fontSize: 10.5,
            horizontalPadding: 10,
            onPressed: null,
            decorative: true,
          ),
        ),
      ),
    ],
  );
}
