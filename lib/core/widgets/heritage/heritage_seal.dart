import 'package:flutter/material.dart';

import 'heritage_icon.dart';

/// Ấn tròn đỏ son viền vàng chứa một icon (huy hiệu trụ cột, đồng Xu...).
class HeritageSeal extends StatelessWidget {
  const HeritageSeal({
    required this.icon,
    this.size = 36,
    this.iconSize,
    super.key,
  });

  final String icon;
  final double size;

  /// Mặc định bằng một nửa [size].
  final double? iconSize;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF8F2118), Color(0xFF4D0D09)],
      ),
      border: Border.all(color: const Color(0xFFE2BA60), width: 1.2),
    ),
    child: Center(
      child: HeritageIcon(
        icon,
        size: iconSize ?? size * .5,
        color: const Color(0xFFF8E1A6),
      ),
    ),
  );
}
