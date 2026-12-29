import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../domain/kd_board.dart';
import '../../../domain/kd_board_views.dart';
import '../../../domain/kd_cast.dart';
import 'kd_element_color.dart';

/// Bảng "Trường Sinh & Thần Sát": mỗi hào một thẻ, trong đó quẻ Chủ, Hỗ, Biến
/// đều có vượng suy, Trường Sinh theo ngày và tháng, thần sát và Phục Thần.
Future<void> showKdStatesSheet(BuildContext context, KdCast cast) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _StatesSheet(cast: cast),
    );

const _names = ['Sơ', 'Nhị', 'Tam', 'Tứ', 'Ngũ', 'Thượng'];

class _StatesSheet extends StatelessWidget {
  const _StatesSheet({required this.cast});

  final KdCast cast;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxBody = (media.size.height - media.padding.vertical - 150).clamp(
      260.0,
      900.0,
    );
    final chu = {for (final l in cast.boardLines) l.position: l};
    final bian = {for (final l in kdBianLines(cast)) l.position: l};
    final ho = {for (final l in kdHoLines(cast)) l.position: l};
    final positions = [for (var p = 6; p >= 1; p--) p];
    final day = cast.calendar.day?.chi ?? '';
    final month = cast.calendar.month?.chi ?? '';
    return HeritageSheetFrame(
      title: 'Trường Sinh & Thần Sát',
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxBody),
        child: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                '12 cung Trường Sinh tính theo ngày'
                '${day.isEmpty ? '' : ' $day'} và tháng'
                '${month.isEmpty ? '' : ' $month'}.',
                style: HeritageText.sans(
                  size: 12,
                  color: HeritageColors.inkMuted,
                  height: 1.4,
                ),
              ),
            ),
            for (final p in positions)
              if (chu[p] != null)
                _HaoCard(
                  position: p,
                  moving: chu[p]!.isMoving,
                  rows: [
                    ('Chủ', chu[p]!),
                    if (ho[p] != null) ('Hỗ', ho[p]!),
                    if (bian[p] != null) ('Biến', bian[p]!),
                  ],
                ),
          ],
        ),
      ),
    );
  }
}

class _HaoCard extends StatelessWidget {
  const _HaoCard({
    required this.position,
    required this.moving,
    required this.rows,
  });

  final int position;
  final bool moving;
  final List<(String, KdBoardLine)> rows;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: moving
            ? HeritageColors.crimson.withValues(alpha: .06)
            : Colors.white.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: moving
              ? HeritageColors.crimson.withValues(alpha: .35)
              : HeritageColors.gold.withValues(alpha: .6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                'Hào ${_names[position - 1]}',
                style: HeritageText.serif(
                  size: 14,
                  color: moving ? HeritageColors.crimson : HeritageColors.ink,
                ),
              ),
              if (moving)
                Text(
                  'động',
                  style: HeritageText.sans(
                    size: 12,
                    weight: 700,
                    color: HeritageColors.crimson,
                  ),
                ),
            ],
          ),
          for (final (tag, line) in rows) _StateRow(tag: tag, line: line),
        ],
      ),
    ),
  );
}

class _StateRow extends StatelessWidget {
  const _StateRow({required this.tag, required this.line});

  final String tag;
  final KdBoardLine line;

  @override
  Widget build(BuildContext context) {
    final n = line.ben;
    final ts = [
      if (line.tsDay.isNotEmpty) 'ngày ${line.tsDay}',
      if (line.tsMonth.isNotEmpty) 'tháng ${line.tsMonth}',
    ].join(' · ');
    final phuc = line.phucThan;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 44,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 2),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: HeritageColors.gold.withValues(alpha: .2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                tag,
                style: HeritageText.sans(
                  size: 10.5,
                  weight: 700,
                  color: HeritageColors.bronze,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      '${n.lucThan} · ${n.can} ${n.chi}',
                      style: HeritageText.sans(size: 12, weight: 700),
                    ),
                    Text(
                      n.element,
                      style: HeritageText.sans(
                        size: 11,
                        weight: 700,
                        color: kdElementColor(n.element),
                      ),
                    ),
                    if (line.monthStrength.isNotEmpty)
                      Text(
                        line.monthStrength,
                        style: HeritageText.sans(
                          size: 11,
                          weight: 700,
                          color: _strengthColor(line.monthStrength),
                        ),
                      ),
                  ],
                ),
                if (ts.isNotEmpty) _Note('Trường Sinh: $ts'),
                if (phuc != null) _Note('Phục thần: ${phuc.label}', bold: true),
                if (line.thanSat.isNotEmpty)
                  _Note('Sao: ${line.thanSat.join(' · ')}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text, {this.bold = false});

  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: HeritageText.sans(
      size: 10.5,
      weight: bold ? 600 : 400,
      color: bold ? HeritageColors.bronze : HeritageColors.inkMuted,
      height: 1.4,
    ),
  );
}

Color _strengthColor(String s) => switch (s) {
  'Vượng' || 'Tướng' => const Color(0xFF2F6B4F),
  'Hưu' => HeritageColors.bronze,
  _ => HeritageColors.crimson,
};
