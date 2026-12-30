import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/hexagram_glyph.dart';
import '../../../domain/kd_yarrow.dart';
import 'kd_yarrow_fan.dart';

/// Tên loại hào theo số 6–9 (cách gọi cổ).
String kdYarrowKind(int value) => switch (value) {
  6 => 'Lão Âm · hào động',
  7 => 'Thiếu Dương',
  8 => 'Thiếu Âm',
  _ => 'Lão Dương · hào động',
};

/// Sân khấu của một lần rút cỏ thi, ba nhịp trên cùng một [animation] (0 → 1):
///
/// 1. bó chia ba lần biến (xem [KdYarrowFan]);
/// 2. gần xong mới rút một que ra khỏi bó, giơ lên và sáng lên;
/// 3. que mờ đi, hào vừa ra hiện to một nhịp rồi nhường chỗ cho bảng 6 hào.
///
/// Chỉ vẽ lại bằng `repaint` / lớp riêng nhỏ, không dựng lại cây widget mỗi
/// khung hình. Chạm vào sân khấu khi đang chạy gọi [onSkip].
class KdYarrowStage extends StatelessWidget {
  const KdYarrowStage({
    required this.animation,
    required this.draw,
    this.onSkip,
    super.key,
  });

  /// Chiều cao cố định để bố cục không nhảy giữa các nhịp.
  static const height = 150.0;

  final Animation<double> animation;
  final KdYarrowDraw? draw;
  final VoidCallback? onSkip;

  // Mốc thời gian (phần trăm của [animation]).
  static const splitStart = 0.0;
  static const splitEnd = .56;
  static const pullStart = .52;
  static const pullEnd = .70;
  static const stalkFadeStart = .74;
  static const stalkFadeEnd = .84;
  static const resultIn = .76;
  static const resultShown = .86;
  static const resultOut = .94;

  @override
  Widget build(BuildContext context) {
    final fanProgress = CurvedAnimation(
      parent: animation,
      curve: const Interval(splitStart, splitEnd),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onSkip,
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedBuilder(
                  animation: animation,
                  child: KdYarrowFan(animation: fanProgress, draw: draw),
                  builder: (context, fan) {
                    final t = animation.value;
                    // Bó mờ đi lúc que được rút và hào hiện, sáng lại khi hết.
                    final dim =
                        _ramp(t, pullEnd, resultIn) *
                        (1 - _ramp(t, resultOut, 1));
                    return dim == 0
                        ? fan!
                        : Opacity(opacity: 1 - .72 * dim, child: fan);
                  },
                ),
              ),
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _StalkPainter(animation)),
                ),
              ),
              if (draw != null)
                // Số hào hiện ra rồi tan đi bằng Opacity + Transform: để riêng
                // một lớp vẽ, kẻo mỗi khung hình vẽ lại cả khung nền tối.
                Positioned.fill(
                  child: RepaintBoundary(
                    child: _Result(animation: animation, value: draw!.value),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

double _ramp(double t, double from, double to) =>
    ((t - from) / (to - from)).clamp(0.0, 1.0);

class _StalkPainter extends CustomPainter {
  _StalkPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  static const _length = 100.0;
  static final _glowWide = Paint()
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 16;
  static final _glowNear = Paint()
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 10;
  static final _core = Paint()
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 4.6;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    if (t < KdYarrowStage.pullStart || t >= KdYarrowStage.stalkFadeEnd) return;

    final pull = Curves.easeOutCubic.transform(
      _ramp(t, KdYarrowStage.pullStart, KdYarrowStage.pullEnd),
    );
    final fade =
        1 - _ramp(t, KdYarrowStage.stalkFadeStart, KdYarrowStage.stalkFadeEnd);
    final cx = size.width / 2;
    final center = Offset.lerp(
      Offset(cx, size.height - 64),
      Offset(cx, 54),
      pull,
    )!;
    const half = _length / 2;
    final a = center.translate(0, -half);
    final b = center.translate(0, half);

    // Sáng nhất lúc giơ lên, tắt dần cùng lúc hào hiện.
    final glow = pull * fade;
    if (glow > 0) {
      canvas
        ..drawLine(
          a,
          b,
          _glowWide
            ..color = const Color(0xFFF5DC93).withValues(alpha: .13 * glow),
        )
        ..drawLine(
          a,
          b,
          _glowNear
            ..color = const Color(0xFFF5DC93).withValues(alpha: .26 * glow),
        );
    }
    canvas.drawLine(
      a,
      b,
      _core..color = const Color(0xFFF6DE9C).withValues(alpha: fade),
    );
  }

  @override
  bool shouldRepaint(_StalkPainter old) => old.animation != animation;
}

/// Hào vừa ra: số 6–9 to, vạch hào và tên loại hào; hiện nhẹ rồi tan đi lúc
/// hào được ghi vào bảng.
class _Result extends StatelessWidget {
  const _Result({required this.animation, required this.value});

  final Animation<double> animation;
  final int value;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: RepaintBoundary(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$value',
                style: HeritageText.serif(
                  size: 46,
                  weight: 700,
                  color: HeritageColors.ritualGoldSoft,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 6),
              YaoBar(
                yao: YaoMark.fromValue(value),
                width: 140,
                height: 9,
                color: HeritageColors.ritualGoldSoft,
                movingColor: HeritageColors.ritualDanger,
              ),
              const SizedBox(height: 8),
              Text(
                kdYarrowKind(value),
                style: HeritageText.sans(
                  size: 14,
                  weight: 700,
                  color: HeritageColors.ritualTitle,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    builder: (context, child) {
      final t = animation.value;
      final appear = _ramp(
        t,
        KdYarrowStage.resultIn,
        KdYarrowStage.resultShown,
      );
      final vanish = _ramp(t, KdYarrowStage.resultOut, 1);
      final opacity = appear * (1 - vanish);
      if (opacity <= 0) return const SizedBox.shrink();
      final scale = Curves.easeOutBack.transform(appear) * (1 - .06 * vanish);
      return Center(
        child: Opacity(
          opacity: opacity,
          child: Transform.scale(scale: .7 + .3 * scale, child: child),
        ),
      );
    },
  );
}
