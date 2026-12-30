import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';

/// Công tắc hai lựa chọn kiểu web ("Bắc trên | Nam trên", "Phổ thông |
/// Chuyên sâu"): khung viền vàng, mục đang chọn tô đặc.
class PtSegmented<T> extends StatelessWidget {
  const PtSegmented({
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onSelect,
    required this.semanticLabel,
    this.selectedColor = HeritageColors.crimson,
    super.key,
  });

  final List<T> options;
  final T? selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelect;

  /// Tên của nhóm cho trình đọc màn hình (vd. "Chế độ xem").
  final String semanticLabel;
  final Color selectedColor;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: semanticLabel,
    child: Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: HeritageColors.silkIvory,
        border: Border.all(color: HeritageColors.gold),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: Semantics(
                button: true,
                selected: option == selected,
                excludeSemantics: true,
                label: labelOf(option),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(option),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 40),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: option == selected
                          ? selectedColor
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        labelOf(option),
                        maxLines: 1,
                        style: HeritageText.sans(
                          size: 12,
                          weight: 700,
                          color: option == selected
                              ? HeritageColors.onCrimson
                              : HeritageColors.inkLabel,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
