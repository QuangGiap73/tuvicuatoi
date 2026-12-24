import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../domain/daily_view.dart';
import '../controllers/daily_ui_providers.dart';

/// Hai nút chuyển chế độ: Vận Cá Nhân / Lịch Vạn Niên.
class DailyTabSwitch extends ConsumerWidget {
  const DailyTabSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(dailyTabProvider);
    return Row(
      children: [
        for (final tab in DailyTab.values) ...[
          if (tab != DailyTab.values.first) const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              selected: tab == current,
              child: HeritageCapsButton(
                label: tab.label,
                expand: true,
                size: HeritageCapsSize.pill,
                fontSize: 12,
                tone: tab == current ? HeritageTone.crimson : HeritageTone.gold,
                onPressed: () =>
                    ref.read(dailyTabProvider.notifier).select(tab),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
