import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_compass.dart';
import '../../domain/pt_format.dart';
import '../../domain/pt_heading_filter.dart';
import '../../state/pt_hub_state.dart';
import '../painters/pt_dial_face_painter.dart';
import '../painters/pt_dial_geometry.dart';
import '../painters/pt_dial_overlay_painter.dart';

/// La Kinh 24 Sơn. Chạm hoặc kéo trên mặt la bàn để đặt hướng nhà; mặt tĩnh
/// (vòng độ, 24 Sơn, 8 quái) nằm trong `RepaintBoundary` riêng, kéo chỉ vẽ lại
/// lớp phủ (Sơn được tô, kim) và chữ ở tâm.
///
/// Khi [tracking] (đang đo bằng la bàn điện thoại) cả mặt la bàn xoay để hướng
/// đo luôn ở đỉnh như la bàn thật, chữ ở tâm đứng yên, chạm / kéo tạm tắt.
/// Xoay bằng `AnimatedRotation` (chỉ đổi ma trận, không vẽ lại mặt).
class PtCompassDial extends StatefulWidget {
  const PtCompassDial({
    required this.facingDeg,
    required this.onChanged,
    required this.orientation,
    required this.mode,
    this.tracking = false,
    super.key,
  });

  final bool tracking;
  final double facingDeg;
  final ValueChanged<double> onChanged;
  final PtOrientation orientation;
  final PtViewMode mode;

  @override
  State<PtCompassDial> createState() => _PtCompassDialState();
}

class _PtCompassDialState extends State<PtCompassDial> {
  int? _lastMountain;

  /// Số vòng xoay đang hiển thị, liên tục (không nhảy khi qua 0°/360°).
  double _turns = 0;

  bool get _northTop => widget.orientation == PtOrientation.northTop;

  double get _rotationDeg => _northTop ? 0 : 180;

  /// Đưa [_turns] về giá trị gần nhất có phần lẻ đúng với mục tiêu: hướng đo ở
  /// đỉnh khi đang đo, mặt dựng thẳng khi không.
  void _settle() {
    final target = widget.tracking
        ? -(widget.facingDeg + _rotationDeg) / 360
        : 0.0;
    final d = ptAngleDiff(_turns * 360, target * 360) / 360;
    _turns += d;
  }

  @override
  void initState() {
    super.initState();
    _settle();
  }

  @override
  void didUpdateWidget(PtCompassDial old) {
    super.didUpdateWidget(old);
    if (old.facingDeg != widget.facingDeg ||
        old.tracking != widget.tracking ||
        old.orientation != widget.orientation) {
      _settle();
    }
  }

  void _touch(Offset local, double size) {
    if (widget.tracking) return;
    final deg = PtDialGeometry(size, northTop: _northTop).degreeAt(local);
    final index = PtCompassReading.at(deg).facing.index;
    // Rung nhẹ mỗi khi qua ranh sang Sơn khác để người dùng "nghe" được ranh.
    if (_lastMountain != null && _lastMountain != index) {
      HapticFeedback.selectionClick();
    }
    _lastMountain = index;
    widget.onChanged(deg);
  }

  @override
  Widget build(BuildContext context) {
    final reading = PtCompassReading.at(widget.facingDeg);
    final researcher = widget.mode == PtViewMode.researcher;
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.maxWidth.clamp(0.0, 460.0);
        return Center(
          child: Semantics(
            label: 'La Kinh 24 Sơn',
            value:
                '${ptDialSemanticValue(widget.facingDeg)}, '
                'mặt tiền ${reading.facing.direction}, Sơn ${reading.facing.name}',
            hint: 'Vuốt lên hoặc xuống để chỉnh từng độ',
            increasedValue: ptDialSemanticValue(widget.facingDeg + 1),
            decreasedValue: ptDialSemanticValue(widget.facingDeg - 1),
            onIncrease: () => widget.onChanged(widget.facingDeg + 1),
            onDecrease: () => widget.onChanged(widget.facingDeg - 1),
            child: ExcludeSemantics(
              child: SizedBox(
                width: size,
                height: size,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => _touch(d.localPosition, size),
                  onPanStart: (d) => _touch(d.localPosition, size),
                  onPanUpdate: (d) => _touch(d.localPosition, size),
                  onPanEnd: (_) => _lastMountain = null,
                  child: Stack(
                    children: [
                      AnimatedRotation(
                        turns: _turns,
                        duration: widget.tracking
                            ? const Duration(milliseconds: 120)
                            : const Duration(milliseconds: 320),
                        curve: widget.tracking
                            ? Curves.linear
                            : Curves.easeOutCubic,
                        child: Stack(
                          children: [
                            RepaintBoundary(
                              child: CustomPaint(
                                size: Size.square(size),
                                painter: PtDialFacePainter(northTop: _northTop),
                              ),
                            ),
                            RepaintBoundary(
                              child: CustomPaint(
                                size: Size.square(size),
                                painter: PtDialOverlayPainter(
                                  facingDeg: widget.facingDeg,
                                  reading: reading,
                                  northTop: _northTop,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Center(
                        child: _CenterReadout(
                          reading: reading,
                          deg: widget.facingDeg,
                          researcher: researcher,
                          width: size * 0.344,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Chữ ở tâm la bàn (nền tối): "HƯỚNG NHÀ · 134,5° · Mặt tiền … · Lưng nhà …".
class _CenterReadout extends StatelessWidget {
  const _CenterReadout({
    required this.reading,
    required this.deg,
    required this.researcher,
    required this.width,
  });

  final PtCompassReading reading;
  final double deg;
  final bool researcher;
  final double width;

  @override
  Widget build(BuildContext context) {
    final diameter = width;
    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Color(0xFF2A1A14), HeritageColors.ritualMid],
        ),
        border: Border.fromBorderSide(
          BorderSide(color: HeritageColors.ritualGold, width: 1.5),
        ),
      ),
      padding: EdgeInsets.all(diameter * 0.17),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'HƯỚNG NHÀ',
              style: HeritageText.sans(
                size: 10,
                weight: 700,
                color: HeritageColors.ritualGoldSoft,
                letterSpacing: 1,
              ),
            ),
            Text(
              '${ptFormatDeg(deg)}°',
              style: HeritageText.serif(
                size: 24,
                weight: 700,
                color: HeritageColors.ritualTitle,
                height: 1.1,
              ),
            ),
            Text(
              researcher
                  ? 'Tọa ${reading.sitting.name} · Hướng ${reading.facing.name}'
                  : 'Mặt tiền ${reading.facing.direction}',
              style: HeritageText.sans(
                size: 11,
                weight: 600,
                color: HeritageColors.ritualGoldSoft,
              ),
            ),
            Text(
              researcher
                  ? '${reading.facing.palace} · ${reading.facing.element}'
                  : 'Lưng nhà ${reading.sitting.direction}',
              style: HeritageText.sans(
                size: 10,
                color: HeritageColors.ritualText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
