import 'package:flutter/material.dart';

import '../../assets/heritage_art.dart';
import '../../theme/heritage_tokens.dart';

/// Nền giấy dó: gradient ấm cộng texture ở độ mờ 35%, như prototype v15.
class HeritageBackground extends StatelessWidget {
  const HeritageBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(gradient: HeritageColors.parchmentGradient),
    child: Stack(
      fit: StackFit.expand,
      children: [
        const IgnorePointer(
          child: Image(
            image: AssetImage(HeritageArt.parchmentTexture),
            fit: BoxFit.cover,
            opacity: AlwaysStoppedAnimation(.35),
            // Texture vuông 560px, không cần giải mã lớn hơn.
            filterQuality: FilterQuality.low,
            excludeFromSemantics: true,
          ),
        ),
        child,
      ],
    ),
  );
}

/// Đường chia cách có hoa sen ở giữa, dưới tiêu đề mục.
class HeritageLotusDivider extends StatelessWidget {
  const HeritageLotusDivider({super.key});

  @override
  Widget build(BuildContext context) => const Image(
    image: AssetImage(HeritageArt.lotusDivider),
    height: 14,
    fit: BoxFit.contain,
    // Độ mờ đặt ngay trong ảnh: không cần `Opacity` (một lớp vẽ riêng).
    opacity: AlwaysStoppedAnimation(.9),
    excludeFromSemantics: true,
  );
}

/// Tiêu đề mục: chữ Lora đỏ son viết hoa, kèm đường chia hoa sen.
class HeritageSectionTitle extends StatelessWidget {
  const HeritageSectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        title,
        textAlign: TextAlign.center,
        style: HeritageText.serif(
          size: 11,
          weight: 600,
          color: HeritageColors.crimson,
          letterSpacing: .9,
        ),
      ),
      const SizedBox(height: 11),
      const HeritageLotusDivider(),
    ],
  );
}
