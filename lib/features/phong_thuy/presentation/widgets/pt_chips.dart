import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';

/// Chia chip thành các hàng đều nhau, mỗi hàng [perRow] ô rộng bằng nhau.
class PtChipRows extends StatelessWidget {
  const PtChipRows({required this.perRow, required this.children, super.key});

  final int perRow;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final gap = perRow == 8 ? 6.0 : 8.0;
    return Column(
      children: [
        for (var start = 0; start < children.length; start += perRow) ...[
          if (start > 0) const SizedBox(height: 8),
          Row(
            children: [
              for (var i = start; i < start + perRow; i++) ...[
                if (i > start) SizedBox(width: gap),
                Expanded(
                  child: i < children.length ? children[i] : const SizedBox(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

/// Chip chọn nhanh một hướng.
class PtDirectionChip extends StatelessWidget {
  const PtDirectionChip({
    required this.label,
    required this.semantic,
    required this.selected,
    required this.onTap,
    this.sub,
    super.key,
  });

  final String label;

  /// Dòng nhỏ dưới nhãn (Chuyên sâu: Sơn và độ); null thì chỉ một dòng.
  final String? sub;
  final String semantic;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: semantic,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: selected ? HeritageColors.crimson : HeritageColors.silkIvory,
          border: Border.all(
            color: selected ? HeritageColors.crimson : HeritageColors.gold,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  style: HeritageText.sans(
                    size: 12,
                    weight: 700,
                    color: selected
                        ? HeritageColors.onCrimson
                        : HeritageColors.inkLabel,
                  ),
                ),
                if (sub != null)
                  Text(
                    sub!,
                    maxLines: 1,
                    style: HeritageText.sans(
                      size: 10,
                      color: selected
                          ? HeritageColors.goldHighlight
                          : HeritageColors.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
