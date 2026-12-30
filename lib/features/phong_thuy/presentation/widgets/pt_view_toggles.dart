import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../state/pt_hub_state.dart';
import '../providers/pt_hub_provider.dart';
import 'pt_toggles.dart';

/// Hai công tắc dùng chung của trang: Bắc trên / Nam trên (chỉ La Kinh và Bản
/// Đồ 9 Góc) và Phổ thông / Chuyên sâu (ba phần đầu). Màn hẹp hoặc chữ lớn
/// thì xếp dọc. Phần không có công tắc nào thì không chiếm chỗ.
class PtViewToggles extends ConsumerWidget {
  const PtViewToggles({required this.part, super.key});

  final PtHubPart part;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!part.hasOrientation && !part.hasViewMode) {
      return const SizedBox.shrink();
    }
    final settings = ref.watch(ptViewSettingsProvider);
    final controller = ref.read(ptViewSettingsProvider.notifier);
    final scaled = MediaQuery.textScalerOf(context).scale(1) > 1.15;
    final children = <Widget>[
      if (part.hasOrientation)
        PtSegmented<PtOrientation>(
          options: PtOrientation.values,
          selected: settings.orientation,
          labelOf: (o) => o.label,
          onSelect: controller.setOrientation,
          semanticLabel: 'Chiều la bàn',
        ),
      if (part.hasViewMode)
        PtSegmented<PtViewMode>(
          options: PtViewMode.values,
          selected: settings.mode,
          labelOf: (m) => m.label,
          onSelect: controller.setMode,
          semanticLabel: 'Chế độ xem',
          selectedColor: HeritageColors.inkLabel,
        ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final sideBySide =
            children.length == 1 || (!scaled && box.maxWidth >= 300);
        if (sideBySide) {
          return Row(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: children[i]),
              ],
            ],
          );
        }
        return Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              children[i],
            ],
          ],
        );
      },
    );
  }
}
