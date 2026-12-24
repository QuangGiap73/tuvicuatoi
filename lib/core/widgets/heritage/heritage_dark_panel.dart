import 'package:flutter/material.dart';

import '../../assets/heritage_art.dart';
import 'heritage_frame.dart';

/// Thẻ gỗ gụ viền vàng có hoạ tiết chiêm tinh mờ phía sau nội dung.
/// Dùng cho thẻ Hero, thẻ vận khí, thẻ giờ Hoàng Đạo.
class HeritageDarkPanel extends StatelessWidget {
  const HeritageDarkPanel({
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(26, 24, 26, 26),
    this.style = HeritageFrameStyle.cardDark,
    this.textureOpacity = .18,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final HeritageFrameStyle style;
  final double textureOpacity;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: HeritageFrame(
      style: style,
      padding: padding,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Image(
                image: const AssetImage(HeritageArt.astrologyTexture),
                fit: BoxFit.cover,
                opacity: AlwaysStoppedAnimation(textureOpacity),
                filterQuality: FilterQuality.low,
                excludeFromSemantics: true,
              ),
            ),
          ),
          child,
        ],
      ),
    ),
  );
}
