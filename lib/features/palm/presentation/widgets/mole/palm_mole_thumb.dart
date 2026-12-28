import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/palm_mole.dart';
import '../result/palm_roi_image.dart';

/// Ảnh nhỏ (chỉ xem) của bàn tay kèm các nốt đã luận giải.
class PalmMoleThumb extends StatelessWidget {
  const PalmMoleThumb({
    required this.url,
    required this.items,
    required this.onReload,
    super.key,
  });

  final String? url;
  final List<PalmMoleItem> items;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: LayoutBuilder(
      builder: (context, box) {
        final size = box.maxWidth;
        const dot = 20.0;
        return Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0x55F0D388)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: ColoredBox(
                    color: const Color(0x66000000),
                    child: RepaintBoundary(
                      child: PalmRoiImage(
                        url: url,
                        onFailed: () {},
                        onReload: onReload,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            for (var i = 0; i < items.length; i++)
              Positioned(
                left: items[i].x.clamp(0.0, 1.0) * size - dot / 2,
                top: items[i].y.clamp(0.0, 1.0) * size - dot / 2,
                child: IgnorePointer(
                  child: _MiniDot(number: i + 1, tone: items[i].tone),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _MiniDot extends StatelessWidget {
  const _MiniDot({required this.number, required this.tone});

  final int number;
  final PalmMoleTone tone;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: tone.color,
      border: Border.all(color: Colors.white, width: 1.2),
    ),
    child: Text(
      '$number',
      style: const TextStyle(
        fontFamily: HeritageText.sansFamily,
        fontSize: 9,
        fontWeight: FontWeight.w800,
        color: Colors.white,
        height: 1,
      ),
    ),
  );
}
