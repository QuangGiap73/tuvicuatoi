import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../providers/kd_result_view_provider.dart';

/// Công tắc hai nửa "Quẻ chủ | Quẻ biến" của tab Lục Hào, kiểu như web: nền be
/// bo góc, nửa đang chọn là một thanh trắng ngà nổi nhẹ với chữ đậm, nửa còn
/// lại chỉ là chữ nhạt. Vùng chạm mỗi nửa cao 48px dù thanh vẽ thấp hơn.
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
    decoration: BoxDecoration(
      color: HeritageColors.gold.withValues(alpha: .2),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: HeritageColors.gold.withValues(alpha: .35)),
    ),
    child: Row(
      children: [
        for (final v in KdBoardView.values)
          Expanded(
            child: _Segment(
              label: v.label,
              selected: v == selected,
              onTap: () => onSelect(v),
            ),
          ),
      ],
    ),
  );
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: selected ? HeritageColors.silkIvory : null,
              borderRadius: BorderRadius.circular(9),
              border: selected
                  ? Border.all(
                      color: HeritageColors.gold.withValues(alpha: .55),
                    )
                  : null,
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: Color(0x1F2E1206),
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: HeritageText.sans(
                  size: 12,
                  weight: selected ? 700 : 600,
                  color: selected
                      ? HeritageColors.ink
                      : HeritageColors.inkMuted,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
