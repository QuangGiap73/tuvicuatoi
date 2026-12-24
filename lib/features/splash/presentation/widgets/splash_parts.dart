import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/assets/heritage_art.dart';
import '../../../../core/theme/heritage_tokens.dart';

const splashBase = Color(0xFF16100E);
const splashGold = Color(0xFFD4AF37);
const splashPaleGold = Color(0xFFE7C87E);

/// Nền hoa văn vàng trên gỗ gụ. Vẽ một lần trong [RepaintBoundary] nên không
/// tốn gì khi các phần khác của màn hình chuyển động.
///
/// Ảnh nguồn tỉ lệ 460:818 nhưng điện thoại có tỉ lệ rất khác nhau. Cắt kiểu
/// `cover` sẽ mất viền hai bên, nên ảnh được ghép 3 đoạn theo chiều dọc: hai
/// đầu giữ nguyên tỉ lệ (hoa văn góc không méo), đoạn giữa chỉ là mảng màu
/// chuyển sắc nên kéo giãn thoải mái.
class SplashBackground extends StatelessWidget {
  const SplashBackground({super.key});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _TalismanPainter(HeritageArt.image(HeritageArt.talisman)),
      size: Size.infinite,
    ),
  );
}

class _TalismanPainter extends CustomPainter {
  _TalismanPainter(this.image);

  final ui.Image? image;

  // Vị trí cắt trong ảnh nguồn (pixel): hoa văn trên kết thúc quanh y=200,
  // hoa văn dưới bắt đầu quanh y=640.
  static const _topSource = 200.0;
  static const _bottomSource = 640.0;

  static final _brush = Paint()..filterQuality = FilterQuality.medium;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = splashBase);
    final img = image;
    if (img != null) {
      final scale = size.width / img.width;
      final topHeight = _topSource * scale;
      final bottomHeight = (img.height - _bottomSource) * scale;
      void blit(Rect src, Rect dst) =>
          canvas.drawImageRect(img, src, dst, _brush);
      final w = img.width.toDouble();
      if (topHeight + bottomHeight < size.height) {
        blit(
          Rect.fromLTWH(0, 0, w, _topSource),
          Rect.fromLTWH(0, 0, size.width, topHeight),
        );
        blit(
          Rect.fromLTWH(0, _topSource, w, _bottomSource - _topSource),
          Rect.fromLTRB(
            0,
            topHeight - .5,
            size.width,
            size.height - bottomHeight + .5,
          ),
        );
        blit(
          Rect.fromLTWH(0, _bottomSource, w, img.height - _bottomSource),
          Rect.fromLTWH(
            0,
            size.height - bottomHeight,
            size.width,
            bottomHeight,
          ),
        );
      } else {
        // Màn hình quá lùn để ghép 3 đoạn: cắt kiểu cover.
        final fit = math.max(size.width / img.width, size.height / img.height);
        final srcW = size.width / fit, srcH = size.height / fit;
        blit(
          Rect.fromLTWH(
            (img.width - srcW) / 2,
            (img.height - srcH) / 2,
            srcW,
            srcH,
          ),
          rect,
        );
      }
    }
    // Giống CSS `radial-gradient(circle at 50% 38%, ...)` của prototype: tâm ở
    // 38% chiều cao, bán kính tới góc xa nhất, nên viền hoa văn vẫn sáng.
    final center = Offset(size.width / 2, size.height * .38);
    final radius = math.sqrt(
      math.pow(math.max(center.dx, size.width - center.dx), 2) +
          math.pow(math.max(center.dy, size.height - center.dy), 2),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          const [Color(0x24D4AF37), Color(0x571A0B09), Color(0xBD100807)],
          const [0, .6, 1],
        ),
    );
    // Viền vàng mảnh sát mép màn hình.
    canvas.drawRect(
      rect.deflate(.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0x8CD4AF37),
    );
  }

  @override
  bool shouldRepaint(_TalismanPainter old) => old.image != image;
}

/// Dòng đầu trang: "HỆ SINH THÁI DI SẢN VIỆT" kẹp giữa hai bông sen nhỏ.
class SplashHeader extends StatelessWidget {
  const SplashHeader({super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            'assets/images/heritage/icons/lotus_small.svg',
            width: 13,
            height: 13,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'HỆ SINH THÁI DI SẢN VIỆT',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HeritageText.sans(
                size: 10,
                weight: 700,
                color: splashPaleGold,
                letterSpacing: 2.2,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SvgPicture.asset(
            'assets/images/heritage/icons/lotus_small.svg',
            width: 13,
            height: 13,
          ),
        ],
      ),
      const SizedBox(height: 14),
      Container(
        width: 96,
        height: 1,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0x00D4AF37), splashGold, Color(0x00D4AF37)],
          ),
        ),
      ),
    ],
  );
}

/// Ấn triện "印" trong vòng tròn đỏ sẫm viền vàng, có quầng sáng bên ngoài.
class SplashSeal extends StatelessWidget {
  const SplashSeal({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 84,
      height: 84,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0x57D4AF37)),
        gradient: const RadialGradient(
          colors: [Color(0x24D4AF37), Color(0x00D4AF37)],
          stops: [0, .72],
        ),
      ),
      child: Container(
        width: 64,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFD9B45A)),
          gradient: const RadialGradient(
            colors: [Color(0xFF6A1B13), Color(0xFF340C08), Color(0xFF1E0705)],
            stops: [0, .6, 1],
          ),
        ),
        child: Text(
          '印',
          style: HeritageText.serif(
            size: 30,
            color: const Color(0xFFF2D58A),
          ).copyWith(fontFamilyFallback: const ['Signs']),
        ),
      ),
    ),
  );
}

/// Nhãn "ĐANG KHỞI TẠO THIÊN BÀN" + phần trăm và thanh tiến độ mảnh.
///
/// Tiến độ = max(đà chạy chậm theo thời gian, mức tối thiểu theo các bước khởi
/// động đã xong), nên thanh luôn nhích đều mà không hứa hẹn quá mức. Chỉ khối
/// này dựng lại theo từng khung hình (nằm trong [RepaintBoundary]).
class SplashProgress extends StatelessWidget {
  const SplashProgress({required this.creep, required this.floor, super.key});

  /// Đà chạy theo thời gian, 0–1.
  final Animation<double> creep;

  /// Mức tối thiểu theo các bước khởi động thật, 0–1.
  final double floor;

  @override
  Widget build(BuildContext context) {
    final labelStyle = HeritageText.sans(
      size: 10,
      color: const Color(0xD9E7C87E),
      letterSpacing: .5,
    );
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: creep,
        builder: (context, _) {
          final value = math.max(
            Curves.easeOutCubic.transform(creep.value) * .92,
            floor,
          );
          final percent = '${(value * 100).round()}%';
          return Semantics(
            label: 'Đang khởi tạo',
            value: percent,
            excludeSemantics: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('ĐANG KHỞI TẠO THIÊN BÀN', style: labelStyle),
                    ),
                    Text(percent, style: labelStyle),
                  ],
                ),
                const SizedBox(height: 7),
                Container(
                  height: 6,
                  // 6 = viền 1 + đệm 1 + phần đã chạy cao 2 + đệm 1 + viền 1.
                  padding: const EdgeInsets.all(1),
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: const Color(0x38D4AF37),
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: const Color(0x59D4AF37)),
                  ),
                  child: FractionallySizedBox(
                    widthFactor: value.clamp(0.0, 1.0),
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(1),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFC9A35B),
                            Color(0xFFF5DC93),
                            Color(0xFFD4AF37),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
