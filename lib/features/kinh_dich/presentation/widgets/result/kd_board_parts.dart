import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import 'kd_element_color.dart';

// Bề rộng các cột cố định; hai cột chữ (Lục Thú, Lục Thân) chia phần còn lại.
const kdBoardWLine = 30.0;
const kdBoardWYao = 42.0;
const kdBoardWRole = 48.0;
const kdBoardWChevron = 14.0;

const _ung = Color(0xFF2F6B4F);

/// Nhãn viên thuốc nhỏ: Thế, Ứng, KV. [fill] tô nền nhạt (Thế / Ứng).
class KdBoardPill extends StatelessWidget {
  const KdBoardPill(this.text, this.color, {this.fill = false, super.key});

  final String text;
  final Color color;
  final bool fill;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: fill ? color.withValues(alpha: .12) : null,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: color.withValues(alpha: .7)),
    ),
    child: Text(
      text,
      maxLines: 1,
      style: HeritageText.sans(size: 11.5, weight: 700, color: color),
    ),
  );
}

Color kdRoleColor(String role) => role == 'Thế' ? HeritageColors.crimson : _ung;

/// "Mậu Tý · Thủy": Can Chi mờ, hành tô màu ngũ hành.
class KdCanChiElement extends StatelessWidget {
  const KdCanChiElement(this.can, this.chi, this.element, {super.key});

  final String can;
  final String chi;
  final String element;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$can $chi · ',
          style: HeritageText.sans(size: 11.5, color: HeritageColors.inkMuted),
        ),
        TextSpan(
          text: element,
          style: HeritageText.sans(
            size: 11.5,
            weight: 700,
            color: kdElementColor(element),
          ),
        ),
      ],
    ),
  );
}

/// Nhãn quan hệ hào động – hào biến ("Hồi đầu sinh") dưới Lục Thân.
class KdBianTag extends StatelessWidget {
  const KdBianTag(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: HeritageText.sans(
      size: 11,
      weight: 700,
      color: HeritageColors.crimson,
    ),
  );
}

/// Dòng Phục Thần nằm riêng dưới hàng hào, rộng hết cỡ để không bị bóp.
class KdPhucLine extends StatelessWidget {
  const KdPhucLine(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: kdBoardWLine, top: 4, right: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(
            Icons.subdirectory_arrow_right_rounded,
            size: 14,
            color: HeritageColors.bronze,
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            'Phục: $label',
            style: HeritageText.sans(
              size: 11,
              weight: 600,
              color: HeritageColors.bronze,
              height: 1.35,
            ),
          ),
        ),
      ],
    ),
  );
}
