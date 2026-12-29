import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';

/// Hàng 3 nút hoa sen rời nhau (như thiết kế KD-01): mục đang chọn đỏ son, các
/// mục còn lại vàng. Các nút luôn **bằng nhau** và cân hai bên. Đủ chỗ thì chia
/// đều bề ngang một hàng; nếu chật, mọi nhãn cùng thu nhỏ một tỉ lệ (không có
/// nhãn to nhãn nhỏ). Màn hẹp hoặc chữ lớn quá thì các nút xuống hàng, vẫn
/// bằng nhau và căn giữa, giữ nhãn đủ lớn để đọc.
class KdPillTabs extends StatelessWidget {
  const KdPillTabs({
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.unselectedTone = HeritageTone.gold,
    this.badgeIndex,
    this.badgeHint,
    super.key,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  /// Màu nút chưa chọn (vàng; gỗ tối khi đặt trong khung tối).
  final HeritageTone unselectedTone;

  /// Nút có chấm nhỏ báo "có nội dung" (ví dụ đã có bài luận), và lời gợi ý
  /// đọc màn hình đi kèm.
  final int? badgeIndex;
  final String? badgeHint;

  static const _fontSize = 12.5;
  static const _gap = 8.0;

  /// Bề ngang hoa văn hai đầu nút + lề (đo thật: nút rộng hơn nhãn 45,4px).
  static const _ornaments = 47.0;

  /// Nhãn được thu nhỏ tối đa tới mức này trước khi chuyển sang xuống hàng.
  static const _minShrink = .75;

  Widget _pill(int i, {double fontSize = _fontSize}) {
    final pill = HeritageCapsButton(
      label: labels[i],
      size: HeritageCapsSize.pill,
      expand: true,
      shrinkLabel: true,
      fontSize: fontSize,
      horizontalPadding: 6,
      tone: i == selected ? HeritageTone.crimson : unselectedTone,
      onPressed: () => onSelect(i),
    );
    final hasBadge = i == badgeIndex;
    return Semantics(
      selected: i == selected,
      hint: hasBadge ? badgeHint : null,
      child: hasBadge
          ? Stack(
              clipBehavior: Clip.none,
              children: [
                pill,
                const Positioned(top: -1, right: 3, child: _Dot()),
              ],
            )
          : pill,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final style = HeritageText.sans(size: _fontSize, weight: 700);
    return LayoutBuilder(
      builder: (context, box) {
        final widest = [
          for (final l in labels)
            (TextPainter(
              text: TextSpan(text: l, style: style),
              textDirection: TextDirection.ltr,
              textScaler: scaler,
              maxLines: 1,
            )..layout()).width,
        ].reduce((a, b) => a > b ? a : b);
        final each =
            (box.maxWidth - _gap * (labels.length - 1)) / labels.length;
        final scale = ((each - _ornaments) / widest).clamp(0.0, 1.0);
        if (scale < _minShrink) {
          // Quá chật cho một hàng: các nút bằng nhau, căn giữa, xuống hàng.
          final width = (widest + _ornaments).clamp(0.0, box.maxWidth);
          return Wrap(
            alignment: WrapAlignment.center,
            runAlignment: WrapAlignment.center,
            spacing: _gap,
            runSpacing: _gap,
            children: [
              for (var i = 0; i < labels.length; i++)
                SizedBox(width: width, child: _pill(i)),
            ],
          );
        }
        return Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0) const SizedBox(width: _gap),
              Expanded(child: _pill(i, fontSize: _fontSize * scale)),
            ],
          ],
        );
      },
    );
  }
}

/// Chấm đỏ nhỏ trên góc nút, không nhận chạm và không vào cây đọc.
class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: HeritageColors.crimson,
          shape: BoxShape.circle,
          border: Border.fromBorderSide(
            BorderSide(color: HeritageColors.goldHighlight, width: 1.5),
          ),
        ),
        child: SizedBox(width: 11, height: 11),
      ),
    ),
  );
}
