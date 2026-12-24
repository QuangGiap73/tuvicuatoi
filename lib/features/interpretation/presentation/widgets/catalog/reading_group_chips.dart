import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../domain/interpretation_models.dart';
import '../../../domain/reading_catalog_view.dart';
import '../../controllers/interpretation_controller.dart';
import '../../providers/reading_catalog_providers.dart';

/// 4 chip nhóm: Tổng Quan · 12 Cung · Vận Hạn · Gợi Ý (kèm số mục).
class ReadingGroupChips extends ConsumerWidget {
  const ReadingGroupChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(readingSelectedTabProvider);
    final counts = ref.watch(readingTabCountsProvider);
    const tabs = InterpretationTab.values;
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final tab = tabs[i];
          final count = counts[tab] ?? 0;
          return Semantics(
            selected: tab == selected,
            child: HeritageCapsButton(
              label: count > 0 ? '${tab.chipLabel} ($count)' : tab.chipLabel,
              size: HeritageCapsSize.pill,
              fontSize: 11,
              horizontalPadding: 18,
              tone: tab == selected ? HeritageTone.crimson : HeritageTone.gold,
              onPressed: () => ref
                  .read(interpretationControllerProvider.notifier)
                  .selectTab(tab),
            ),
          );
        },
      ),
    );
  }
}
