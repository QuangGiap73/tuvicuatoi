import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_room_rating.dart';

/// Nhãn xếp loại phòng ("Rất tốt" / "Khá ổn" / "Nên điều chỉnh"), màu theo web.
class PtRatingBadge extends StatelessWidget {
  const PtRatingBadge({required this.rating, super.key});

  final PtRating rating;

  @override
  Widget build(BuildContext context) {
    final (background, border, text) = switch (rating) {
      PtRating.ratTot => (0xFFF3E7CC, 0xFFC9A35B, 0xFF4A2E16),
      PtRating.khaOn => (0xFFFAF3E3, 0xFFD8C299, 0xFF5D4B3B),
      PtRating.nenDieuChinh => (0xFFFBF0EB, 0xFFC98A7A, 0xFF7D1E16),
    };
    return _Badge(
      label: rating.label,
      background: Color(background),
      border: Color(border),
      color: Color(text),
    );
  }
}

/// Nhãn hợp / chưa hợp tuổi gia chủ.
class PtAgeBadge extends StatelessWidget {
  const PtAgeBadge({required this.fit, required this.short, super.key});

  final bool fit;
  final bool short;

  @override
  Widget build(BuildContext context) => _Badge(
    label: !fit
        ? 'Chưa hợp tuổi'
        : short
        ? 'Hợp tuổi'
        : 'Hợp tuổi bạn',
    background: fit ? const Color(0xFFEFF6F1) : const Color(0xFFFFFDF7),
    border: fit ? const Color(0xFFA9C9B4) : const Color(0xFFD8C299),
    color: fit ? const Color(0xFF2F5D45) : HeritageColors.crimson,
  );
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.background,
    required this.border,
    required this.color,
  });

  final String label;
  final Color background;
  final Color border;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(
      color: background,
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: HeritageText.sans(size: 11, weight: 700, color: color),
    ),
  );
}
