import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/kd_board_views.dart';
import '../../../domain/kd_cast.dart';
import '../../../domain/kd_hexagram.dart';
import '../../providers/kd_result_view_provider.dart';
import 'kd_board_grid.dart';
import 'kd_board_view_switch.dart';
import 'kd_line_sheet.dart';
import 'kd_states_sheet.dart';

/// Tab "Lục Hào": bảng Nạp Giáp 6 hào của quẻ chủ, và (khi quẻ có hào động)
/// bảng quẻ biến qua công tắc "Quẻ chủ | Quẻ biến". Hào động tô nền đỏ nhạt
/// kèm hào biến; chạm một hào quẻ chủ để xem chi tiết; nút "Cách đọc" giải
/// nghĩa từng cột; nút cuối mở bảng Trường Sinh & Thần Sát của cả 6 hào. Quẻ
/// hỗ không nằm ở đây mà ở tab "Lời quẻ".
class KdBoardTable extends ConsumerWidget {
  const KdBoardTable({required this.cast, super.key});

  final KdCast cast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bianLines = kdBianLines(cast);
    final canSwitch = bianLines.isNotEmpty;
    final view = ref.watch(kdBoardViewProvider);
    final isBian = canSwitch && view == KdBoardView.bian;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canSwitch) ...[
          KdBoardViewSwitch(
            selected: isBian ? KdBoardView.bian : KdBoardView.chu,
            onSelect: ref.read(kdBoardViewProvider.notifier).select,
          ),
          const SizedBox(height: 8),
          Text(
            isBian
                ? 'Quẻ biến · ${cast.bian.hanVietName} — xu hướng về sau.'
                : 'Quẻ chủ · ${cast.ben.hanVietName} — tình hình hiện tại.',
            style: HeritageText.sans(
              size: 11,
              color: HeritageColors.inkLabel,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
        ],
        HeritageFrame(
          fillWidth: true,
          padding: const EdgeInsets.fromLTRB(14, 14, 8, 16),
          child: isBian
              ? KdBoardGrid(
                  lines: bianLines,
                  heading: _heading(cast.bian.palace, 'Cung của quẻ biến'),
                  note:
                      'Lục Thân tính theo cung quẻ chủ'
                      '${_chuPalace(cast)}; Thế / Ứng theo chính quẻ biến.',
                  tags: kdBianTags(cast),
                  hint:
                      'Quẻ biến chỉ để đối chiếu với quẻ chủ, nên không chạm '
                      'vào từng hào.',
                )
              : KdBoardGrid(
                  lines: cast.boardLines,
                  heading: _heading(cast.benPalace, ''),
                  tags: kdBianTags(cast),
                  onTapLine: (line) => showKdLineSheet(context, cast, line),
                  hint:
                      'Chạm vào một hào để xem Phục Thần, thần sát và chi tiết.',
                  footnote: cast.missingLucThan.isEmpty
                      ? null
                      : 'Lục thân vắng mặt: ${cast.missingLucThan.join(', ')}'
                            ' — xem ở mục Phục Thần của từng hào.',
                ),
        ),
        const SizedBox(height: 12),
        _StatesButton(onTap: () => showKdStatesSheet(context, cast)),
      ],
    );
  }
}

String _heading(KdPalaceInfo? palace, String fallback) => palace == null
    ? fallback
    : 'Cung ${palace.name} (${palace.element}) · ${palace.position}';

String _chuPalace(KdCast cast) {
  final p = cast.benPalace;
  return p == null ? '' : ' (${p.name} · ${p.element})';
}

class _StatesButton extends StatelessWidget {
  const _StatesButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Xem Trường Sinh và Thần Sát của cả 6 hào',
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: HeritageColors.gold),
          color: Colors.white.withValues(alpha: .35),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.table_rows_outlined,
              size: 18,
              color: HeritageColors.bronze,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Trường Sinh & Thần Sát của 6 hào',
                style: HeritageText.sans(
                  size: 12,
                  weight: 600,
                  color: HeritageColors.bronze,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: HeritageColors.bronze,
            ),
          ],
        ),
      ),
    ),
  );
}
