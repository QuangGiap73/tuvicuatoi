import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../domain/kd_board.dart';
import '../../../domain/kd_cast.dart';
import '../../../domain/kd_passage.dart';

/// Chi tiết một hào của bảng Nạp Giáp: Thế/Ứng, Lục Thần, Lục Thân, Can Chi,
/// vượng suy, Không Vong, hào biến, Phục Thần.
Future<void> showKdLineSheet(
  BuildContext context,
  KdCast cast,
  KdBoardLine line,
) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (_) => _LineSheet(cast: cast, line: line),
);

class _LineSheet extends StatelessWidget {
  const _LineSheet({required this.cast, required this.line});

  final KdCast cast;
  final KdBoardLine line;

  List<(String, String)> _facts() {
    final bian = line.bian;
    final phuc = line.phucThan;
    final status = [
      if (line.isTuanKhong) 'Tuần Không',
      if (line.isNguyetPha) 'Nguyệt Phá',
      if (line.isNhatXung) 'Nhật Xung',
      if (line.isAmDong) 'Ám Động',
    ];
    return [
      ('Vị trí', line.roleMarker ?? ''),
      ('Lục Thần', line.lucThu),
      ('Lục Thân', line.ben.lucThan),
      (
        'Can Chi',
        [
          '${line.ben.can} ${line.ben.chi}'.trim(),
          if (line.ben.element.isNotEmpty) '(${line.ben.element})',
        ].join(' '),
      ),
      (
        'Hào',
        '${line.isYang ? 'Dương' : 'Âm'}'
            '${line.isMoving ? ' · hào động (${line.value == 9 ? 'lão dương ○' : 'lão âm ×'})' : ''}',
      ),
      ('Vượng suy theo tháng', line.monthStrength),
      ('Trường Sinh theo ngày', line.tsDay),
      ('Trường Sinh theo tháng', line.tsMonth),
      ('Trạng thái', status.join(' · ')),
      ('Thần sát', line.thanSat.join(', ')),
      if (bian != null) ('Biến thành', bian.label),
      ('Quan hệ biến', kdBianRelationLabel(line.bianRelation)),
      if (phuc != null) ('Phục Thần', phuc.label),
    ].where((f) => f.$2.trim().isNotEmpty).toList();
  }

  @override
  Widget build(BuildContext context) {
    final facts = _facts();
    return HeritageSheetFrame(
      title: 'Hào ${line.position} · ${line.ben.label}',
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .6,
        ),
        child: SingleChildScrollView(
          child: HeritageFrame(
            style: HeritageFrameStyle.cardCompact,
            fillWidth: true,
            shadow: false,
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
            child: Column(
              children: [
                for (var i = 0; i < facts.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 14, color: Color(0x33C9A35B)),
                  _Fact(label: facts[i].$1, value: facts[i].$2),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        flex: 4,
        child: Text(
          label,
          style: HeritageText.sans(size: 12, color: HeritageColors.inkMuted),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        flex: 5,
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: HeritageText.sans(
            size: 12.5,
            weight: 700,
            color: HeritageColors.ink,
            height: 1.4,
          ),
        ),
      ),
    ],
  );
}
