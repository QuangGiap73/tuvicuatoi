import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/kd_board.dart';
import 'kd_board_guide_sheet.dart';
import 'kd_board_row.dart';

/// Dưới bề rộng này (phần trong khung) thì xếp tầng từng hàng thay cho cột.
const _minColumnsWidth = 290.0;

/// Phần ruột của một bảng Lục Hào: dòng cung + nút "Cách đọc", tiêu đề cột, 6
/// hàng hào (hào 6 ở trên), chú giải Thế / Ứng / KV. Dùng chung cho quẻ chủ,
/// quẻ biến và bảng quẻ hỗ; khung bao quanh do nơi dùng quyết định.
class KdBoardGrid extends StatelessWidget {
  const KdBoardGrid({
    required this.lines,
    required this.heading,
    this.note,
    this.tags = const {},
    this.onTapLine,
    this.hint,
    this.footnote,
    super.key,
  });

  /// 6 hào, thứ tự bất kỳ; bảng tự xếp hào 6 lên trên.
  final List<KdBoardLine> lines;

  /// "Cung Khảm (Thủy) · Nhất thế".
  final String heading;

  /// Lời lưu ý dưới dòng cung (cách tính Lục Thân…).
  final String? note;

  /// Nhãn quan hệ hào động – hào biến theo vị trí hào.
  final Map<int, String> tags;

  /// null: hàng chỉ để xem, không chạm được.
  final ValueChanged<KdBoardLine>? onTapLine;
  final String? hint;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final rows = [...lines]..sort((a, b) => b.position.compareTo(a.position));
    final hasKv = rows.any((l) => l.isTuanKhong);
    final bigText = MediaQuery.textScalerOf(context).scale(12) / 12 > 1.2;
    return LayoutBuilder(
      builder: (context, box) {
        // Chật quá thì bỏ các cột, xếp tầng từng hàng để chữ không bị bóp gãy.
        final compact = bigText || box.maxWidth < _minColumnsWidth;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Wrap: màn hẹp thì nút "Cách đọc" xuống dòng thay vì ép tên cung
            // xuống nhiều dòng.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(
                  heading,
                  style: HeritageText.sans(
                    size: 12.5,
                    weight: 600,
                    color: HeritageColors.inkLabel,
                  ),
                ),
                const _GuideButton(),
              ],
            ),
            if (note != null) ...[
              const SizedBox(height: 2),
              Text(
                note!,
                style: HeritageText.sans(
                  size: 12,
                  color: HeritageColors.inkMuted,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 6),
            if (!compact) const _HeaderRow(),
            const Divider(height: 8, color: Color(0x55C9A35B)),
            for (final line in rows)
              KdBoardRow(
                line: line,
                compact: compact,
                tag: tags[line.position],
                onTap: onTapLine == null ? null : () => onTapLine!(line),
              ),
            const SizedBox(height: 10),
            _Legend(showKv: hasKv),
            if (hint != null) ...[const SizedBox(height: 10), _TapHint(hint!)],
            if (footnote != null) ...[
              const SizedBox(height: 10),
              Text(
                footnote!,
                style: HeritageText.sans(
                  size: 12,
                  color: HeritageColors.inkMuted,
                  height: 1.45,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _GuideButton extends StatelessWidget {
  const _GuideButton();

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Cách đọc bảng Lục Hào',
    excludeSemantics: true,
    onTap: () => showKdBoardGuideSheet(context),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showKdBoardGuideSheet(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          widthFactor: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: HeritageColors.gold),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.help_outline_rounded,
                  size: 15,
                  color: HeritageColors.bronze,
                ),
                const SizedBox(width: 4),
                Text(
                  'Cách đọc',
                  style: HeritageText.sans(
                    size: 12,
                    weight: 600,
                    color: HeritageColors.bronze,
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

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    final style = HeritageText.sans(
      size: 10.5,
      weight: 700,
      color: HeritageColors.bronze,
    );
    Widget cell(String t, {double? width, int flex = 1, TextAlign? align}) {
      final text = FittedBox(
        fit: BoxFit.scaleDown,
        alignment: align == TextAlign.center
            ? Alignment.center
            : Alignment.centerLeft,
        child: Text(t, maxLines: 1, style: style),
      );
      return width == null
          ? Expanded(flex: flex, child: text)
          : SizedBox(width: width, child: text);
    }

    return Row(
      children: [
        cell('HÀO', width: kdBoardWLine),
        cell('LỤC THÚ', flex: 2),
        cell('LỤC THÂN', flex: 3),
        cell('TƯỢNG', width: kdBoardWYao, align: TextAlign.center),
        cell('VỊ', width: kdBoardWRole, align: TextAlign.center),
        const SizedBox(width: kdBoardWChevron),
      ],
    );
  }
}

/// Chú giải Thế / Ứng / KV (KV chỉ hiện khi quẻ có hào Không Vong).
class _Legend extends StatelessWidget {
  const _Legend({required this.showKv});

  final bool showKv;

  @override
  Widget build(BuildContext context) {
    Widget item(String pill, Color color, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        KdBoardPill(pill, color, fill: pill != 'KV'),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: HeritageText.sans(
              size: 11.5,
              color: HeritageColors.inkMuted,
            ),
          ),
        ),
      ],
    );
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        item('Thế', kdRoleColor('Thế'), 'bản thân'),
        item('Ứng', kdRoleColor('Ứng'), 'đối phương'),
        if (showKv)
          item('KV', HeritageColors.inkMuted, 'Không Vong (hào rỗng)'),
      ],
    );
  }
}

class _TapHint extends StatelessWidget {
  const _TapHint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.only(top: 1),
        child: Icon(
          Icons.touch_app_outlined,
          size: 16,
          color: HeritageColors.bronze,
        ),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          text,
          style: HeritageText.sans(
            size: 12,
            color: HeritageColors.inkMuted,
            height: 1.4,
          ),
        ),
      ),
    ],
  );
}
