import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../state/pt_hub_state.dart';

/// Thanh chuyển 5 phần của trang Phong Thủy (như web): mỗi ô hai dòng chữ,
/// ô đang mở nền đỏ son. Đủ chỗ thì 5 ô chia đều một hàng; màn hẹp hoặc chữ
/// lớn thì thanh trượt ngang (mỗi ô đủ rộng để đọc) và tự cuộn tới ô đang mở.
class PtPartNav extends StatefulWidget {
  const PtPartNav({
    required this.selected,
    required this.onSelect,
    this.badges = const {},
    super.key,
  });

  final PtHubPart selected;
  final ValueChanged<PtHubPart> onSelect;

  /// Chữ nhỏ báo tiến độ của từng phần (vd. "2/5" ở phần Phòng).
  final Map<PtHubPart, String> badges;

  /// Bề ngang tối thiểu mỗi ô khi chia đều một hàng.
  static const _minCell = 64.0;
  static const _scrollCell = 92.0;

  /// Bề ngang ô khi trượt: rộng ra theo cỡ chữ để tên phần không bị cắt.
  static double scrollCellWidth(TextScaler scaler) =>
      math.max(_scrollCell, scaler.scale(72) + 12);

  @override
  State<PtPartNav> createState() => _PtPartNavState();
}

class _PtPartNavState extends State<PtPartNav> {
  final _scroll = ScrollController();
  double _cellWidth = PtPartNav._scrollCell;

  @override
  void initState() {
    super.initState();
    // Mở thẳng vào phần ở cuối (?part=) thì thanh trượt đã hiện đúng ô.
    if (widget.selected.index > 0) _reveal(animate: false);
  }

  @override
  void didUpdateWidget(PtPartNav old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) _reveal();
  }

  /// Cuộn để ô đang chọn nằm trong thanh trượt (nếu đang ở chế độ trượt).
  void _reveal({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final pos = _scroll.position;
      final target =
          (widget.selected.index * _cellWidth -
                  (pos.viewportDimension - _cellWidth) / 2)
              .clamp(0.0, pos.maxScrollExtent);
      if (animate) {
        _scroll.animateTo(
          target,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      } else {
        _scroll.jumpTo(target);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Widget _cell(PtHubPart part, {double? width}) {
    final on = part == widget.selected;
    final badge = widget.badges[part];
    final cell = Semantics(
      button: true,
      selected: on,
      label: part.semanticLabel,
      hint: badge,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onSelect(part),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
          decoration: BoxDecoration(
            color: on ? HeritageColors.crimson : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  part.line1,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: HeritageText.sans(
                    size: 11,
                    weight: 700,
                    color: on ? HeritageColors.onCrimson : HeritageColors.ink,
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  badge == null ? part.line2 : '${part.line2} · $badge',
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: HeritageText.sans(
                    size: 10,
                    weight: 500,
                    color: on
                        ? HeritageColors.goldHighlight
                        : HeritageColors.inkMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return width == null
        ? Expanded(child: cell)
        : SizedBox(width: width, child: cell);
  }

  @override
  Widget build(BuildContext context) {
    final scaled = MediaQuery.textScalerOf(context).scale(1) > 1.15;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF7E9C8),
        border: Border.all(color: HeritageColors.gold),
        borderRadius: BorderRadius.circular(12),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final fits =
              !scaled &&
              box.maxWidth >= PtPartNav._minCell * PtHubPart.values.length;
          if (fits) {
            return Row(children: [for (final p in PtHubPart.values) _cell(p)]);
          }
          _cellWidth = PtPartNav.scrollCellWidth(
            MediaQuery.textScalerOf(context),
          );
          // Cao theo cỡ chữ của máy: hai dòng chữ + đệm, tối thiểu 52.
          final height = math.max(
            52.0,
            MediaQuery.textScalerOf(context).scale(34) + 16,
          );
          return SizedBox(
            height: height,
            child: ListView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              children: [
                for (final p in PtHubPart.values) _cell(p, width: _cellWidth),
              ],
            ),
          );
        },
      ),
    );
  }
}
