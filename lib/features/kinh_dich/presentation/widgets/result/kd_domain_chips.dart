import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/kd_interpretation.dart';

/// Chọn lĩnh vực cho lần luận giải ("Tự nhận diện" là mặc định).
///
/// Lưới hai cột đều nhau (4 hàng cho 8 lĩnh vực) thay cho dòng chip dài ngắn
/// lệch nhau. Chữ lớn hoặc khung rất hẹp thì xếp một cột để nhãn không bị co
/// nhỏ.
class KdDomainChips extends StatelessWidget {
  const KdDomainChips({
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final KdDomain selected;
  final ValueChanged<KdDomain> onSelect;

  static const _gap = 8.0;

  static IconData _icon(KdDomain d) => switch (d) {
    KdDomain.auto => Icons.auto_awesome_rounded,
    KdDomain.congDanh => Icons.work_outline_rounded,
    KdDomain.taiLoc => Icons.savings_outlined,
    KdDomain.tinhDuyen => Icons.favorite_border_rounded,
    KdDomain.hocTap => Icons.menu_book_rounded,
    KdDomain.sucKhoe => Icons.spa_outlined,
    KdDomain.xuatHanh => Icons.explore_outlined,
    KdDomain.tongQuat => Icons.all_inclusive_rounded,
  };

  /// Nhãn ngắn cho ô trong lưới; tên đầy đủ vẫn dùng cho đọc màn hình.
  static String _short(KdDomain d) =>
      d == KdDomain.congDanh ? 'Công danh' : d.label;

  @override
  Widget build(BuildContext context) {
    final single =
        MediaQuery.textScalerOf(context).scale(12) / 12 > 1.25 ||
        MediaQuery.sizeOf(context).width < 330;
    final chips = [
      for (final d in KdDomain.values)
        _Chip(
          label: d.label,
          shortLabel: _short(d),
          icon: _icon(d),
          selected: d == selected,
          onTap: () => onSelect(d),
        ),
    ];
    if (single) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) const SizedBox(height: _gap),
            chips[i],
          ],
        ],
      );
    }
    return Column(
      children: [
        for (var i = 0; i < chips.length; i += 2) ...[
          if (i > 0) const SizedBox(height: _gap),
          Row(
            children: [
              Expanded(child: chips[i]),
              const SizedBox(width: _gap),
              Expanded(
                child: i + 1 < chips.length ? chips[i + 1] : const SizedBox(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String shortLabel;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? HeritageColors.onCrimson : HeritageColors.inkLabel;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? HeritageColors.crimson
                : HeritageColors.silkIvory.withValues(alpha: .8),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? HeritageColors.crimson
                  : HeritageColors.gold.withValues(alpha: .8),
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: selected
                    ? HeritageColors.goldHighlight
                    : HeritageColors.bronze,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    shortLabel,
                    maxLines: 1,
                    style: HeritageText.sans(
                      size: 12.5,
                      weight: 600,
                      color: color,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
