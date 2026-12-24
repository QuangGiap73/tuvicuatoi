import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../assets/heritage_art.dart';
import '../../theme/heritage_tokens.dart';
import 'heritage_frame.dart';

/// Một tab của [HeritageTabBar]: nhãn và icon nét mảnh (SVG, đổi màu khi chọn).
@immutable
class HeritageTabItem {
  const HeritageTabItem({required this.label, required this.iconAsset});

  final String label;
  final String iconAsset;
}

/// Thanh tab đáy v15 "Tử Vi Hoàng Gia".
///
/// Nền giấy dó vàng nhạt, viền vàng đồng phía trên, bông sen nằm đè lên mép
/// trên; tab đang chọn là mảng đỏ son viền vàng (khung 9 mảnh) trượt giữa các
/// tab. Bố cục theo số liệu của bản thiết kế (khung 362 điểm): lề 10, khe 6,
/// mảng chọn cao 45 cách mép trên 9, icon 17, nhãn Lora 10.
///
/// Phần tĩnh nằm trong [RepaintBoundary] nên chỉ mảng chọn trượt mới vẽ lại.
class HeritageTabBar extends StatelessWidget {
  const HeritageTabBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final List<HeritageTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _sidePadding = 10.0;
  static const _gap = 6.0;
  static const _barHeight = 62.0;
  static const _plaqueTop = 9.0;
  static const _plaqueHeight = 45.0;

  /// Chiều cao phần thanh tab (chưa tính vùng an toàn phía dưới).
  static const height = _barHeight;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        RepaintBoundary(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFAF0D7), Color(0xFFEEDCB5)],
              ),
              border: Border(top: BorderSide(color: Color(0xFFC89B45))),
              boxShadow: [
                BoxShadow(
                  color: Color(0x294A260C),
                  blurRadius: 18,
                  offset: Offset(0, -5),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: SizedBox(
                height: _barHeight - 1,
                child: Stack(
                  children: [
                    // Vệt sáng mảnh ngay dưới viền vàng.
                    const Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: 1,
                      child: ColoredBox(color: Color(0xD9FFFDF5)),
                    ),
                    Positioned.fill(
                      child: LayoutBuilder(
                        builder: (context, constraints) =>
                            _buildTabs(constraints.maxWidth),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Bông sen đè lên mép trên, giữa thanh.
        const Positioned(
          top: -5,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Center(
              child: Image(
                image: AssetImage(HeritageArt.lotusDivider),
                width: 181,
                height: 12,
                fit: BoxFit.contain,
                opacity: AlwaysStoppedAnimation(.95),
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabs(double width) {
    final count = items.length;
    final columnWidth = (width - _sidePadding * 2 - _gap * (count - 1)) / count;
    double leftOf(int index) => _sidePadding + index * (columnWidth + _gap);
    // Trừ 1 vì phần này nằm dưới viền 1 điểm của thanh.
    const top = _plaqueTop - 1;
    return Stack(
      // Để bóng của mảng chọn không bị cắt ở mép dưới.
      clipBehavior: Clip.none,
      children: [
        AnimatedPositioned(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          left: leftOf(currentIndex),
          top: top,
          width: columnWidth,
          height: _plaqueHeight,
          child: const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(14)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x5C6C120C),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: HeritageFrame(
                style: HeritageFrameStyle.plaque,
                shadow: false,
                padding: EdgeInsets.zero,
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
        for (var i = 0; i < count; i++)
          Positioned(
            left: leftOf(i),
            top: top,
            width: columnWidth,
            height: _plaqueHeight,
            child: _TabButton(
              item: items[i],
              selected: i == currentIndex,
              onTap: () => onTap(i),
            ),
          ),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final HeritageTabItem item;
  final bool selected;
  final VoidCallback onTap;

  static const _activeIcon = Color(0xFFF7DC94);
  static const _inactiveIcon = Color(0xFF8B6239);
  static const _activeText = Color(0xFFFFF7E2);
  static const _inactiveText = Color(0xFF6E4C35);

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: item.label,
    excludeSemantics: true,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        splashColor: HeritageColors.gold.withValues(alpha: .25),
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: selected ? _activeIcon : _inactiveIcon),
              duration: const Duration(milliseconds: 200),
              builder: (context, color, _) => SvgPicture.asset(
                item.iconAsset,
                width: 17,
                height: 17,
                colorFilter: ColorFilter.mode(color!, BlendMode.srcIn),
              ),
            ),
            const SizedBox(height: 1),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: HeritageText.serif(
                size: 10,
                weight: selected ? 700 : 600,
                color: selected ? _activeText : _inactiveText,
                height: 1.3,
                letterSpacing: -.05,
              ),
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
