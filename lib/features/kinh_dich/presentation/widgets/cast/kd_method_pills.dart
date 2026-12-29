import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../state/kd_cast_state.dart';
import '../../providers/kd_cast_provider.dart';
import '../kd_pill_tabs.dart';

/// Chọn cách gieo: 3 Đồng Xu · Mai Hoa · Cỏ Thi. Đang tung / lập quẻ thì
/// không đổi được (tránh trộn hai cách trong một lần gieo).
class KdMethodPills extends ConsumerWidget {
  const KdMethodPills({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(kdCastProvider.select((s) => s.mode));
    return KdPillTabs(
      labels: [for (final m in KdCastMode.values) m.label],
      selected: mode.index,
      onSelect: (i) =>
          ref.read(kdCastProvider.notifier).setMode(KdCastMode.values[i]),
    );
  }
}
