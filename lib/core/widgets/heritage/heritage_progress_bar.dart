import 'package:flutter/material.dart';

/// Thanh tiến độ v15: rãnh đỏ son nhạt viền vàng, phần đầy chuyển từ đỏ son
/// sang vàng đồng. Thuần màu, không ảnh, nên rẻ để vẽ lại.
class HeritageProgressBar extends StatelessWidget {
  const HeritageProgressBar({
    required this.value,
    this.semanticLabel,
    super.key,
  });

  /// 0..1.
  final double value;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    value: '${(value.clamp(0.0, 1.0) * 100).round()}%',
    child: Container(
      height: 8,
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: const Color(0x1F7D1E16),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0x8CC9A35B)),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: value.clamp(0.0, 1.0),
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              gradient: const LinearGradient(
                colors: [Color(0xFF7D1E16), Color(0xFFC9A35B)],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
