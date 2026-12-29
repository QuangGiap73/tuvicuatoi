import 'package:flutter/material.dart';

import '../../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../domain/kd_board_views.dart';
import '../../../domain/kd_cast.dart';
import 'kd_board_grid.dart';

/// Bảng Nạp Giáp của quẻ Hỗ, mở từ thẻ quẻ Hỗ. Lục Thân tính theo cung của
/// chính quẻ Hỗ nên có thể khác cách tính của quẻ chủ và quẻ biến.
Future<void> showKdHoSheet(BuildContext context, KdCast cast) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _HoSheet(cast: cast),
    );

class _HoSheet extends StatelessWidget {
  const _HoSheet({required this.cast});

  final KdCast cast;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxBody = (media.size.height - media.padding.vertical - 150).clamp(
      260.0,
      900.0,
    );
    final palace = cast.hoBoard?.palace ?? cast.ho.palace;
    return HeritageSheetFrame(
      title: 'Nạp Giáp · ${cast.ho.hanVietName}',
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxBody),
        child: SingleChildScrollView(
          child: KdBoardGrid(
            lines: kdHoLines(cast),
            heading: palace == null
                ? 'Quẻ Hỗ'
                : 'Cung ${palace.name} (${palace.element}) · ${palace.position}',
            note: palace == null
                ? null
                : 'Lục Thân tính theo cung của chính quẻ Hỗ '
                      '(${palace.name} · ${palace.element}).',
          ),
        ),
      ),
    );
  }
}
