import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../state/pt_hub_state.dart';

/// Đầu trang Phong Thủy: dòng chữ nhỏ viết hoa, tiêu đề phần và chip điểm
/// hài hòa của ngôi nhà (chỉ hiện khi đã có kết quả phân tích).
class PtHubHeader extends StatelessWidget {
  const PtHubHeader({
    required this.part,
    required this.mode,
    this.score,
    this.scoreSuffix,
    super.key,
  });

  final PtHubPart part;
  final PtViewMode mode;

  /// Điểm hài hòa tổng hợp 0–100; null thì ẩn chip.
  final int? score;

  /// Hướng nhà kèm sau điểm ("Nam", hoặc tên Sơn ở chế độ Chuyên sâu).
  final String? scoreSuffix;

  static String eyebrow(PtViewMode mode) => mode == PtViewMode.friendly
      ? 'Đo Hướng Nhà · Chọn Góc Tốt · Bài Trí Không Gian'
      : 'Loan Đầu · Bát Trạch · Huyền Không';

  @override
  Widget build(BuildContext context) {
    final title = Text(
      part.title(mode),
      style: HeritageText.serif(
        size: 20,
        color: HeritageColors.ink,
        height: 1.15,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow(mode).toUpperCase(),
          style: HeritageText.sans(
            size: 10,
            weight: 700,
            color: HeritageColors.bronze,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        if (score == null)
          title
        else
          // Tiêu đề dài + chip: xuống hàng khi chật thay vì ép nhau.
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              title,
              PtScoreChip(score: score!, suffix: scoreSuffix),
            ],
          ),
      ],
    );
  }
}

/// Chip điểm "77/100 · Nam".
class PtScoreChip extends StatelessWidget {
  const PtScoreChip({required this.score, this.suffix, super.key});

  final int score;
  final String? suffix;

  String get text =>
      suffix == null || suffix!.isEmpty ? '$score/100' : '$score/100 · $suffix';

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        'Điểm hài hòa $score trên 100${suffix == null ? '' : ', hướng $suffix'}',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: HeritageColors.crimson,
        border: Border.all(color: HeritageColors.gold),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: HeritageText.sans(
          size: 12,
          weight: 700,
          color: HeritageColors.onCrimson,
        ),
      ),
    ),
  );
}
