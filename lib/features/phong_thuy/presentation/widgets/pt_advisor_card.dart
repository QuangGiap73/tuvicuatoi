import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';

/// Khung nền ngà viền vàng dùng chung cho các khối của phần Tư Vấn.
class PtAdvisorCard extends StatelessWidget {
  const PtAdvisorCard({
    required this.child,
    this.border = HeritageColors.gold,
    super.key,
  });

  final Widget child;
  final Color border;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
    decoration: BoxDecoration(
      color: HeritageColors.silkIvory,
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(14),
    ),
    child: child,
  );
}

/// Dòng chữ bấm được (đỏ son), vùng chạm đủ cao.
class PtAdvisorLink extends StatelessWidget {
  const PtAdvisorLink({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1,
          child: Text(
            label,
            style: HeritageText.sans(
              size: 12,
              weight: 700,
              color: HeritageColors.crimson,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Cỡ chữ thân bài của phần Tư Vấn.
TextStyle ptAdvisorBody({
  double size = 12,
  int weight = 400,
  Color color = HeritageColors.ink,
}) => HeritageText.sans(size: size, weight: weight, color: color, height: 1.5);
