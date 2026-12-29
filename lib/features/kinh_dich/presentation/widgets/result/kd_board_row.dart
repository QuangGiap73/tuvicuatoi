import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/hexagram_glyph.dart';
import '../../../domain/kd_board.dart';
import 'kd_board_parts.dart';

export 'kd_board_parts.dart';

/// Một hàng hào của bảng: Hào · Lục Thú · Lục Thân (Can Chi · Hành) · Tượng ·
/// Vị. Hào động tô nền đỏ nhạt kèm hào biến; Phục Thần (nếu có) nằm dòng riêng
/// bên dưới. [onTap] null: hàng chỉ để xem (quẻ biến, quẻ hỗ), không có mũi tên.
class KdBoardRow extends StatelessWidget {
  const KdBoardRow({
    required this.line,
    this.onTap,
    this.tag,
    this.compact = false,
    super.key,
  });

  final KdBoardLine line;
  final VoidCallback? onTap;

  /// Quan hệ hào động – hào biến ("Hồi đầu sinh"), nếu có.
  final String? tag;

  /// Màn hẹp / chữ lớn: xếp tầng thay cho các cột để chữ không bị bóp gãy.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final moving = line.isMoving;
    final color = moving ? HeritageColors.crimson : HeritageColors.ink;
    final role = line.roleMarker;
    final phuc = line.phucThan;
    return Semantics(
      button: onTap != null,
      label:
          'Hào ${line.position}, ${line.ben.label}'
          '${moving ? ', hào động' : ''}'
          '${role != null ? ', $role' : ''}'
          '${role == null && line.isTuanKhong ? ', Không Vong' : ''}'
          '${tag != null ? ', $tag' : ''}'
          '${phuc != null ? ', phục ${phuc.label}' : ''}'
          '${onTap != null ? '. Chạm để xem chi tiết' : ''}',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding: EdgeInsets.fromLTRB(moving ? 4 : 0, 6, 0, 6),
          decoration: moving
              ? BoxDecoration(
                  color: HeritageColors.crimson.withValues(alpha: .09),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: HeritageColors.crimson.withValues(alpha: .35),
                  ),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              compact ? _compact(color) : _columns(color),
              if (phuc != null) KdPhucLine(phuc.label),
            ],
          ),
        ),
      ),
    );
  }

  Widget get _chevron => onTap == null
      ? const SizedBox(width: kdBoardWChevron + 2)
      : const Icon(
          Icons.chevron_right_rounded,
          size: kdBoardWChevron + 2,
          color: HeritageColors.bronze,
        );

  /// Cột Lục Thân: Lục Thân, Can Chi · Hành, hào biến và nhãn quan hệ.
  Widget _detail(Color color) {
    final bian = line.bian;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          line.ben.lucThan,
          style: HeritageText.sans(size: 13, weight: 700, color: color),
        ),
        KdCanChiElement(line.ben.can, line.ben.chi, line.ben.element),
        if (line.isMoving && bian != null)
          Text(
            'Biến: ${bian.lucThan} ${bian.chi} · ${bian.element}',
            style: HeritageText.sans(size: 11, color: HeritageColors.crimson),
          ),
        if (tag != null) KdBianTag(tag!),
      ],
    );
  }

  Widget _columns(Color color) {
    final moving = line.isMoving;
    final role = line.roleMarker;
    return Row(
      children: [
        SizedBox(
          width: kdBoardWLine - (moving ? 4 : 0),
          child: Text(
            'H${line.position}',
            style: HeritageText.sans(size: 12.5, weight: 700, color: color),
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
        Expanded(flex: 3, child: _detail(color)),
        SizedBox(
          width: kdBoardWYao,
          child: Center(
            child: YaoBar(
              yao: YaoMark(isYang: line.isYang, isMoving: moving),
              width: 36,
              height: 7,
            ),
          ),
        ),
        SizedBox(
          width: kdBoardWRole,
          child: Center(
            child: role != null
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    child: KdBoardPill(role, kdRoleColor(role), fill: true),
                  )
                : line.isTuanKhong
                ? const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: KdBoardPill('KV', HeritageColors.inkMuted),
                  )
                : const SizedBox.shrink(),
          ),
        ),
        _chevron,
      ],
    );
  }

  /// Kiểu xếp tầng: dòng trên "H6 · Huyền Vũ" + Thế/Ứng/KV + mũi tên; dòng dưới
  /// Lục Thân, Can Chi · Hành, hào biến và vạch hào.
  Widget _compact(Color color) {
    final moving = line.isMoving;
    final role = line.roleMarker;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              'H${line.position}',
              style: HeritageText.sans(size: 12.5, weight: 700, color: color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                line.lucThu,
                style: HeritageText.sans(
                  size: 12,
                  color: HeritageColors.inkMuted,
                ),
              ),
            ),
            if (role != null)
              KdBoardPill(role, kdRoleColor(role), fill: true)
            else if (line.isTuanKhong)
              const KdBoardPill('KV', HeritageColors.inkMuted),
            _chevron,
          ],
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _detail(color)),
            const SizedBox(width: 8),
            YaoBar(
              yao: YaoMark(isYang: line.isYang, isMoving: moving),
              width: 36,
              height: 7,
            ),
          ],
        ),
      ],
    );
  }
}
