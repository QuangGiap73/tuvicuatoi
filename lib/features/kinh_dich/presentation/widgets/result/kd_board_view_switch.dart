import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../providers/kd_result_view_provider.dart';

/// Công tắc hai nửa "Quẻ chủ | Quẻ biến" của tab Lục Hào. Nửa đang chọn tô đỏ
/// son; mỗi nửa cao tối thiểu 48px cho dễ bấm.
class KdBoardViewSwitch extends StatelessWidget {
  const KdBoardViewSwitch({
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final KdBoardView selected;
  final ValueChanged<KdBoardView> onSelect;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: HeritageColors.gold.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: HeritageColors.gold.withValues(alpha: .8)),
    ),
    child: Row(
      children: [
        for (final v in KdBoardView.values)
          Expanded(
            child: Semantics(
              button: true,
              selected: v == selected,
              label: v.label,
              excludeSemantics: true,
              onTap: () => onSelect(v),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(v),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: v == selected ? HeritageColors.crimson : null,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    v.label,
                    style: HeritageText.sans(
                      size: 12,
                      weight: 700,
                      color: v == selected
                          ? HeritageColors.onCrimson
                          : HeritageColors.bronze,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
