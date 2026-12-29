import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/hexagram_glyph.dart';
import '../../../domain/kd_hexagram.dart';
import '../../../domain/kd_hexagram_index.dart';
import '../../../domain/kd_trigram.dart';
import 'kd_hexagram_card.dart';

/// Ma trận 8×8 của 64 quẻ: cột là Thượng quái, hàng là Hạ quái (thứ tự Tiên
/// Thiên). Hàng/cột tiêu đề luôn hiện vì cả ma trận vừa bề ngang màn hình.
/// Quẻ không khớp bộ lọc được làm mờ và không chạm được.
class KdHexagramMatrix extends StatelessWidget {
  const KdHexagramMatrix({
    required this.index,
    required this.matches,
    required this.onOpen,
    super.key,
  });

  final KdHexagramIndex index;

  /// Số thứ tự các quẻ đang khớp bộ lọc.
  final Set<int> matches;
  final ValueChanged<KdHexagram> onOpen;

  static const _headerWidth = 34.0;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    // Cả 64 ô vẽ chung một lớp; lọc / gõ tìm chỉ vẽ lại lớp này.
    child: Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
      decoration: BoxDecoration(
        color: HeritageColors.silkIvory.withValues(alpha: .7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: HeritageColors.gold.withValues(alpha: .7)),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final cell = (box.maxWidth - _headerWidth) / 8;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: _headerWidth,
                    child: _Header('Hạ\\Thượng', cell: cell, corner: true),
                  ),
                  for (final t in KdTrigram.all) _Header(t.name, cell: cell),
                ],
              ),
              for (final lower in KdTrigram.all)
                Row(
                  children: [
                    SizedBox(
                      width: _headerWidth,
                      child: _Header(lower.name, cell: cell),
                    ),
                    for (final upper in KdTrigram.all)
                      _Cell(
                        hexagram: index.at(upper.id, lower.id),
                        size: cell,
                        dimmed: !matches.contains(
                          index.at(upper.id, lower.id)?.id,
                        ),
                        onOpen: onOpen,
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header(this.text, {required this.cell, this.corner = false});

  final String text;
  final double cell;
  final bool corner;

  @override
  Widget build(BuildContext context) {
    final label = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 1),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          maxLines: 1,
          style: HeritageText.sans(
            size: corner ? 8.5 : 10,
            weight: 700,
            color: HeritageColors.bronze,
          ),
        ),
      ),
    );
    return corner ? label : SizedBox(width: cell, child: label);
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.hexagram,
    required this.size,
    required this.dimmed,
    required this.onOpen,
  });

  final KdHexagram? hexagram;
  final double size;
  final bool dimmed;
  final ValueChanged<KdHexagram> onOpen;

  @override
  Widget build(BuildContext context) {
    final h = hexagram;
    if (h == null) return SizedBox(width: size, height: size);
    final glyphWidth = (size * .52).clamp(12.0, 26.0);
    return Semantics(
      button: !dimmed,
      label: 'Quẻ ${h.id}, ${h.hanVietName}',
      excludeSemantics: true,
      onTap: dimmed ? null : () => onOpen(h),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: dimmed ? null : () => onOpen(h),
        child: SizedBox(
          width: size,
          height: size + 6,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              HexagramGlyph(
                yaos: kdHexagramYaos(h),
                width: glyphWidth,
                yaoHeight: 2.2,
                gap: 1.6,
                isolate: false,
                // Làm mờ bằng độ trong của màu, không dùng Opacity (mỗi ô một
                // lớp vẽ tạm rất nặng khi có hàng chục ô).
                color: dimmed
                    ? HeritageColors.ink.withValues(alpha: .18)
                    : HeritageColors.ink,
              ),
              const SizedBox(height: 2),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${h.id}',
                    style: HeritageText.sans(
                      size: 9,
                      weight: 600,
                      color: dimmed
                          ? HeritageColors.inkMuted.withValues(alpha: .25)
                          : HeritageColors.inkMuted,
                    ),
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
