import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_compass.dart';
import '../../domain/pt_format.dart';
import '../../domain/pt_heading_filter.dart';
import '../painters/pt_room_dial_painter.dart';

/// La bàn nhỏ của một phòng: chạm hoặc kéo để đặt góc (bước 0,5°). Khi
/// [tracking] (đang đo bằng điện thoại) kim theo cảm biến và chạm tạm tắt.
class PtRoomDial extends StatefulWidget {
  const PtRoomDial({
    required this.degree,
    required this.roomName,
    required this.onChanged,
    this.tracking = false,
    super.key,
  });

  final double degree;
  final String roomName;
  final ValueChanged<double> onChanged;
  final bool tracking;

  @override
  State<PtRoomDial> createState() => _PtRoomDialState();
}

class _PtRoomDialState extends State<PtRoomDial> {
  /// Số vòng kim đang hiển thị, liên tục (không quay ngược khi qua 0°/360°).
  late double _turns = widget.degree / 360;

  @override
  void didUpdateWidget(PtRoomDial old) {
    super.didUpdateWidget(old);
    if (old.degree != widget.degree) {
      _turns += ptAngleDiff(_turns * 360, widget.degree) / 360;
    }
  }

  void _touch(Offset local, double size) {
    if (widget.tracking) return;
    final d = local - Offset(size / 2, size / 2);
    // Sát tâm thì góc nhảy lung tung: bỏ qua.
    if (d.distance < size * 12 / 220) return;
    final deg = (math.atan2(d.dx, -d.dy) * 180 / math.pi + 360) % 360;
    widget.onChanged((deg * 2).round() / 2 % 360);
  }

  @override
  Widget build(BuildContext context) {
    final reading = PtCompassReading.at(widget.degree);
    final label = '${ptFormatDeg(widget.degree)}°';
    final direction = reading.facing.direction;
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.maxWidth.clamp(0.0, 220.0);
        final face = Size.square(size);
        return Center(
          child: Semantics(
            label: 'La bàn đo ${widget.roomName}',
            value: '$label hướng $direction',
            increasedValue: '${ptFormatDeg((widget.degree + 1) % 360)}°',
            decreasedValue: '${ptFormatDeg((widget.degree - 1) % 360)}°',
            onIncrease: () => widget.onChanged(widget.degree + 1),
            onDecrease: () => widget.onChanged(widget.degree - 1),
            excludeSemantics: true,
            child: SizedBox.square(
              dimension: size,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => _touch(d.localPosition, size),
                onPanStart: (d) => _touch(d.localPosition, size),
                onPanUpdate: (d) => _touch(d.localPosition, size),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    RepaintBoundary(
                      child: CustomPaint(
                        size: face,
                        painter: const PtRoomDialFacePainter(),
                      ),
                    ),
                    AnimatedRotation(
                      turns: _turns,
                      duration: const Duration(milliseconds: 150),
                      curve: Curves.easeOut,
                      child: RepaintBoundary(
                        child: CustomPaint(
                          size: face,
                          painter: const PtRoomNeedlePainter(),
                        ),
                      ),
                    ),
                    Container(
                      width: size * 68 / 220,
                      height: size * 68 / 220,
                      padding: EdgeInsets.all(size * 8 / 220),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFFFDF6),
                        border: Border.all(
                          color: const Color(0xFFC9A35B),
                          width: 1.6,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              label,
                              style: HeritageText.serif(
                                size: 16,
                                color: HeritageColors.crimson,
                                height: 1.2,
                              ),
                            ),
                            Text(
                              direction,
                              style: HeritageText.sans(size: 10, weight: 700),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
