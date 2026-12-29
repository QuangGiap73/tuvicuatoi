import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/hexagram_glyph.dart';
import '../../../domain/kd_board.dart';
import '../../../domain/kd_cast.dart';
import 'kd_line_sheet.dart';
import 'kd_section_label.dart';

/// Tab "Bảng Nạp Giáp": 6 hào Lục Thần · Lục Thân · Chi · Tượng · Thế/Ứng. Hào
/// động tô nền đỏ nhạt kèm hào biến; chạm một hào để xem đầy đủ chi tiết.
class KdBoardTable extends StatelessWidget {
  const KdBoardTable({required this.cast, super.key});

  final KdCast cast;

  @override
  Widget build(BuildContext context) {
    // Hào 6 ở trên, hào 1 ở dưới như khi đọc quẻ.
    final rows = [...cast.boardLines]
      ..sort((a, b) => b.position.compareTo(a.position));
    final palace = cast.benPalace;
    return HeritageFrame(
      fillWidth: true,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (palace != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Cung ${palace.name} (${palace.element}) · ${palace.position}',
                style: HeritageText.sans(
                  size: 12.5,
                  weight: 600,
                  color: HeritageColors.inkLabel,
                ),
              ),
            ),
          const _HeaderRow(),
          const Divider(height: 8, color: Color(0x55C9A35B)),
          for (final line in rows)
            _LineRow(
              line: line,
              onTap: () => showKdLineSheet(context, cast, line),
            ),
          if (cast.missingLucThan.isNotEmpty) ...[
            const SizedBox(height: 10),
            const KdSectionLabel('LỤC THÂN VẮNG MẶT'),
            const SizedBox(height: 4),
            Text(
              '${cast.missingLucThan.join(', ')} — xem ở mục Phục Thần '
              'của từng hào.',
              style: HeritageText.sans(
                size: 12,
                color: HeritageColors.inkMuted,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Bề rộng các cột cố định (Hào, Tượng, Vị); hai cột chữ chia phần còn lại.
const _wLine = 34.0;
const _wYao = 50.0;
const _wRole = 34.0;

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
      final text = Text(
        t,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: align,
        style: style,
      );
      return width == null
          ? Expanded(flex: flex, child: text)
          : SizedBox(width: width, child: text);
    }

    return Row(
      children: [
        cell('HÀO', width: _wLine),
        cell('LỤC THẦN', flex: 2),
        cell('LỤC THÂN · CHI', flex: 3),
        cell('TƯỢNG', width: _wYao, align: TextAlign.center),
        cell('VỊ', width: _wRole, align: TextAlign.right),
      ],
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.line, required this.onTap});

  final KdBoardLine line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final moving = line.isMoving;
    final color = moving ? HeritageColors.crimson : HeritageColors.ink;
    final role = line.roleMarker;
    return Semantics(
      button: true,
      label:
          'Hào ${line.position}, ${line.ben.label}'
          '${moving ? ', hào động' : ''}'
          '${role != null ? ', $role' : ''}. Chạm để xem chi tiết',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 46),
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding: EdgeInsets.fromLTRB(0, 6, moving ? 6 : 0, 6),
          decoration: moving
              ? BoxDecoration(
                  color: HeritageColors.crimson.withValues(alpha: .09),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: HeritageColors.crimson.withValues(alpha: .35),
                  ),
                )
              : null,
          child: Row(
            children: [
              SizedBox(
                width: _wLine,
                child: Padding(
                  padding: EdgeInsets.only(left: moving ? 4 : 0),
                  child: Text(
                    'H${line.position}',
                    style: HeritageText.sans(
                      size: 12.5,
                      weight: 700,
                      color: color,
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    line.lucThu,
                    style: HeritageText.sans(
                      size: 12,
                      color: HeritageColors.inkMuted,
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.ben.label,
                      style: HeritageText.sans(
                        size: 12.5,
                        weight: 700,
                        color: color,
                      ),
                    ),
                    if (moving && line.bian != null)
                      Text(
                        'Biến: ${line.bian!.label}',
                        style: HeritageText.sans(
                          size: 11,
                          color: HeritageColors.crimson,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                width: _wYao,
                child: Center(
                  child: YaoBar(
                    yao: YaoMark(isYang: line.isYang, isMoving: moving),
                    width: 42,
                    height: 6,
                  ),
                ),
              ),
              SizedBox(
                width: _wRole,
                child: Text(
                  role ?? (line.isTuanKhong ? 'KV' : '·'),
                  textAlign: TextAlign.right,
                  style: HeritageText.sans(
                    size: 12,
                    weight: 700,
                    color: switch (role) {
                      'Thế' => HeritageColors.crimson,
                      'Ứng' => const Color(0xFF2F6B4F),
                      _ => HeritageColors.inkMuted,
                    },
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
