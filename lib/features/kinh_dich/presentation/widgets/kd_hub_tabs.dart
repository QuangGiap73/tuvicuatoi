import 'package:flutter/material.dart';

import '../../state/kd_hub_state.dart';
import 'kd_pill_tabs.dart';

/// Ba nút chuyển tab của Phòng Gieo Quẻ (Gieo Quẻ · 64 Quẻ · Sổ Quẻ).
class KdHubTabs extends StatelessWidget {
  const KdHubTabs({required this.selected, required this.onSelect, super.key});

  final KdHubTab selected;
  final ValueChanged<KdHubTab> onSelect;

  @override
  Widget build(BuildContext context) => KdPillTabs(
    labels: [for (final t in KdHubTab.values) t.label],
    selected: selected.index,
    onSelect: (i) => onSelect(KdHubTab.values[i]),
  );
}
