import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_analysis.dart';
import '../../domain/pt_grid_guidance.dart';
import '../../domain/pt_stars.dart';

const _line = Color(0xFFC9AE7A);
const _inner = Color(0xFFEAE0C8);

/// Lưới 3×3 của bản đồ nhà. Phổ thông: hướng, mặt tiền / lưng nhà, nhãn góc và
/// hợp tuổi. Chuyên sâu: Sơn · Vận · Hướng tinh, Lưu niên, Bát Trạch.
class PtMapGrid extends StatelessWidget {
  const PtMapGrid({
    required this.analysis,
    required this.researcher,
    required this.northTop,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final PtAnalysis analysis;
  final bool researcher;
  final bool northTop;

  /// Tên cung đang xem chi tiết.
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final order = northTop ? ptGridNorthTop : ptGridSouthTop;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: _line),
          left: BorderSide(color: _line),
        ),
      ),
      child: Column(
        children: [
          for (var row = 0; row < 3; row++)
            // Ba ô cùng hàng cao bằng nhau.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final palace in order.sublist(row * 3, row * 3 + 3))
                    Expanded(child: _cell(palace)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _cell(String palace) {
    final stars = analysis.huyenKhong.palaces[palace];
    if (stars == null) return const SizedBox.shrink();
    final duNien = palace == 'Trung'
        ? null
        : analysis.cungPhi?.duNienByPalace[palace];
    return _PtCell(
      key: ValueKey('pt-cell-$palace'),
      stars: stars,
      van: analysis.huyenKhong.van,
      duNien: duNien,
      nguHoang: analysis.luuNien.nguHoangPalace == palace,
      researcher: researcher,
      selected: selected == palace,
      onTap: () => onSelect(palace),
    );
  }
}

class _PtCell extends StatelessWidget {
  const _PtCell({
    required this.stars,
    required this.van,
    required this.duNien,
    required this.nguHoang,
    required this.researcher,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final PtPalaceStars stars;
  final int van;
  final PtDuNien? duNien;
  final bool nguHoang;
  final bool researcher;
  final bool selected;
  final VoidCallback onTap;

  bool get _center => stars.palace == 'Trung';

  String get _name =>
      _center ? (researcher ? 'Trung cung' : 'Giữa nhà') : stars.direction;

  String? get _mark => stars.isFacing
      ? (researcher ? 'Hướng' : 'Mặt tiền')
      : stars.isSitting
      ? (researcher ? 'Tọa' : 'Lưng nhà')
      : null;

  String _semantics(PtGridGuidance g) => [
    _name,
    ?_mark,
    if (researcher) ...[
      'Sơn ${stars.shanStar}',
      'Vận ${stars.vanStar}',
      'Hướng ${stars.xiangStar}',
      if (stars.annualStar != null) 'Lưu niên ${stars.annualStar}',
      if (nguHoang) 'Ngũ Hoàng' else ?duNien?.name,
    ] else ...[
      g.badge,
      if (duNien != null)
        duNien!.isAuspicious ? 'Hợp tuổi bạn' : 'Ưu tiên góc khác',
    ],
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final guidance = ptGridGuidance(stars, van);
    final mark = _mark;
    final background = selected
        ? const Color(0xFFF3E4C3)
        : stars.isFacing
        ? const Color(0xFFFAF3E4)
        : HeritageColors.silkIvory;
    return Semantics(
      button: true,
      selected: selected,
      label: _semantics(guidance),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            border: const Border(
              right: BorderSide(color: _line),
              bottom: BorderSide(color: _line),
            ),
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: selected
                  ? Border.all(color: HeritageColors.crimson, width: 1.5)
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(7, 8, 7, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(mark),
                  const SizedBox(height: 8),
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: _inner)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: researcher ? _researcher() : _friendly(guidance),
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

  Widget _header(String? mark) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // Ô hẹp: nhãn "Mặt tiền" tự xuống dòng dưới tên hướng.
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        runSpacing: 2,
        children: [
          Text(
            _name,
            style: HeritageText.sans(size: 11, weight: 700, height: 1.25),
          ),
          if (mark != null)
            Text(
              mark.toUpperCase(),
              style:
                  HeritageText.sans(
                    size: 8.5,
                    weight: 800,
                    color: stars.isFacing
                        ? HeritageColors.crimson
                        : HeritageColors.inkLabel,
                  ).copyWith(
                    decoration: TextDecoration.underline,
                    decorationColor: stars.isFacing
                        ? HeritageColors.crimson
                        : HeritageColors.bronze,
                  ),
            ),
        ],
      ),
      if (researcher)
        Text(
          stars.palace,
          style: HeritageText.sans(size: 9.5, color: HeritageColors.inkMuted),
        ),
    ],
  );

  Widget _friendly(PtGridGuidance g) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        g.compactBadge,
        style: HeritageText.sans(
          size: 10,
          weight: 700,
          color: g.isBest ? HeritageColors.crimson : HeritageColors.inkLabel,
          height: 1.3,
        ),
      ),
      if (duNien != null)
        Text(
          duNien!.isAuspicious ? 'Hợp tuổi bạn' : 'Ưu tiên góc khác',
          style: HeritageText.sans(
            size: 9.5,
            color: HeritageColors.inkMuted,
            height: 1.3,
          ),
        ),
    ],
  );

  Widget _researcher() {
    Text star(String text, PtStarStatus? status) => Text(
      text,
      style: HeritageText.sans(
        size: 10.5,
        weight: status == null ? 500 : 700,
        color: status == PtStarStatus.vuongKhi
            ? HeritageColors.crimson
            : status == null
            ? HeritageColors.inkMuted
            : HeritageColors.ink,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Chữ lớn ở ô hẹp thì tự xuống dòng thay vì tràn.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 3,
          children: [
            star('S${stars.shanStar}', stars.shanStatus),
            star('V${stars.vanStar}', null),
            star('H${stars.xiangStar}', stars.xiangStatus),
          ],
        ),
        const SizedBox(height: 3),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 4,
          children: [
            Text(
              'LN ${stars.annualStar ?? '-'}',
              style: HeritageText.sans(size: 9, color: HeritageColors.inkMuted),
            ),
            if (nguHoang)
              Text(
                'Ngũ Hoàng',
                style: HeritageText.sans(
                  size: 9,
                  weight: 700,
                  color: HeritageColors.crimson,
                ),
              )
            else if (duNien != null)
              Text(
                duNien!.name,
                style: HeritageText.sans(
                  size: 9,
                  weight: 600,
                  color: HeritageColors.inkLabel,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
