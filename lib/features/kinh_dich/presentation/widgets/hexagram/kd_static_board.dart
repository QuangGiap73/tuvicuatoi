import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/hexagram_glyph.dart';
import '../../../domain/kd_board.dart';
import '../../providers/kd_hexagram_sim_provider.dart';
import '../kd_notice_card.dart';
import '../result/kd_section_label.dart';

const _wLine = 34.0;
const _wYao = 50.0;
const _wRole = 34.0;

/// Tab "Nạp Giáp": bảng Can Chi · Lục Thân của quẻ khi tĩnh. Hào đang bật động
/// được tô nền.
class KdStaticBoard extends ConsumerWidget {
  const KdStaticBoard({
    required this.hexagramId,
    required this.board,
    super.key,
  });

  final int hexagramId;
  final KdBoardSide? board;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final side = board;
    if (side == null || side.lines.isEmpty) {
      return const KdNoticeCard(
        title: 'Chưa có bảng Nạp Giáp',
        message: 'Quẻ này chưa có dữ liệu Nạp Giáp. Hãy xem phần Kinh Văn.',
      );
    }
    final moving = ref.watch(kdHexagramSimProvider(hexagramId));
    final rows = [...side.lines]
      ..sort((a, b) => b.position.compareTo(a.position));
    final palace = side.palace;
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
                [
                  'Cung ${palace.name} (${palace.element}) · ${palace.position}',
                  if (side.quaiThanChi.isNotEmpty)
                    'Quái thân ${side.quaiThanChi}',
                ].join(' · '),
                style: HeritageText.sans(
                  size: 12.5,
                  weight: 600,
                  color: HeritageColors.inkLabel,
                  height: 1.4,
                ),
              ),
            ),
          const _Header(),
          const Divider(height: 8, color: Color(0x55C9A35B)),
          for (final line in rows)
            _Row(line: line, moving: moving.contains(line.position)),
          if (side.missingLucThan.isNotEmpty) ...[
            const SizedBox(height: 10),
            const KdSectionLabel('LỤC THÂN VẮNG MẶT'),
            const SizedBox(height: 4),
            Text(
              '${side.missingLucThan.join(', ')} — xem Phục Thần ở từng hào.',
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

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final style = HeritageText.sans(
      size: 10.5,
      weight: 700,
      color: HeritageColors.bronze,
    );
    Widget cell(String t, {double? width, TextAlign? align}) {
      final text = Text(
        t,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: align,
        style: style,
      );
      return width == null
          ? Expanded(child: text)
          : SizedBox(width: width, child: text);
    }

    return Row(
      children: [
        cell('HÀO', width: _wLine),
        cell('LỤC THÂN · CAN CHI'),
        cell('TƯỢNG', width: _wYao, align: TextAlign.center),
        cell('VỊ', width: _wRole, align: TextAlign.right),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.line, required this.moving});

  final KdSideLine line;
  final bool moving;

  @override
  Widget build(BuildContext context) {
    final color = moving ? HeritageColors.crimson : HeritageColors.ink;
    final role = line.roleMarker;
    final e = line.entry;
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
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
                style: HeritageText.sans(size: 12.5, weight: 700, color: color),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.label,
                  style: HeritageText.sans(
                    size: 12.5,
                    weight: 700,
                    color: color,
                  ),
                ),
                Text(
                  '${e.can} ${e.chi}',
                  style: HeritageText.sans(
                    size: 11,
                    color: HeritageColors.inkMuted,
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
              role ?? '',
              textAlign: TextAlign.right,
              style: HeritageText.sans(
                size: 11.5,
                weight: 700,
                color: role == 'Ứng'
                    ? const Color(0xFF2F6B4F)
                    : HeritageColors.crimson,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
