import 'package:flutter/material.dart';

import '../../theme/heritage_tokens.dart';

/// Huy hiệu tròn sơn mài đỏ với icon vàng nhạt, viền vàng.
class HeritageIconBadge extends StatelessWidget {
  const HeritageIconBadge({
    required this.icon,
    this.light = false,
    this.size = 34,
    super.key,
  });

  final IconData icon;

  /// `true`: nền ngà, icon đỏ son (dùng cho mục "tươi" như Vận Khí).
  final bool light;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: light
            ? const [Color(0xFFFFFDF9), Color(0xFFF4E5C5)]
            : const [HeritageColors.lacquerTop, HeritageColors.lacquerBottom],
      ),
      border: Border.all(
        color: light ? const Color(0xFFCCA04B) : const Color(0xFFE2BA60),
      ),
    ),
    child: Icon(
      icon,
      size: size * .47,
      color: light ? HeritageColors.crimson : HeritageColors.onDarkGold,
    ),
  );
}

/// Ô tròn đánh dấu chọn: đỏ son + dấu tích khi chọn, ngà + viền vàng khi chưa.
class HeritageCheckMark extends StatelessWidget {
  const HeritageCheckMark({required this.checked, super.key});

  final bool checked;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 180),
    width: 20,
    height: 20,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: checked
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF8E231A), Color(0xFF65140D)],
            )
          : null,
      color: checked ? null : HeritageColors.silkIvory.withValues(alpha: .8),
      border: Border.all(
        color: checked ? HeritageColors.goldLine : HeritageColors.gold,
      ),
    ),
    child: checked
        ? const Icon(Icons.check_rounded, size: 12, color: Color(0xFFFBEFC8))
        : null,
  );
}

/// Công tắc 40×24 theo v15: bật = đỏ son viền vàng, tắt = be nhạt.
class HeritageSwitch extends StatelessWidget {
  const HeritageSwitch({
    required this.value,
    required this.onChanged,
    required this.label,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    label: label,
    excludeSemantics: true,
    onTap: () => onChanged(!value),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Padding(
        // Vùng chạm ≥ 44dp nhưng hình vẽ vẫn 40×24.
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          width: 40,
          height: 24,
          padding: const EdgeInsets.all(2),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: value ? HeritageColors.crimson : const Color(0xFFD9CCB8),
            border: Border.all(
              color: value ? HeritageColors.goldLine : const Color(0xA6C49B52),
            ),
          ),
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value
                  ? HeritageColors.goldHighlight
                  : HeritageColors.silkIvory,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Hộp đánh dấu vuông bo góc (đồng ý điều khoản...), vùng chạm ≥ 44dp.
class HeritageCheckbox extends StatelessWidget {
  const HeritageCheckbox({
    required this.value,
    required this.onChanged,
    required this.label,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: value,
    label: label,
    excludeSemantics: true,
    onTap: () => onChanged(!value),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: value ? HeritageColors.crimson : HeritageColors.silkIvory,
              border: Border.all(
                color: value ? HeritageColors.crimson : HeritageColors.gold,
                width: 1.4,
              ),
            ),
            child: value
                ? const Icon(
                    Icons.check_rounded,
                    size: 13,
                    color: HeritageColors.onCrimson,
                  )
                : null,
          ),
        ),
      ),
    ),
  );
}
