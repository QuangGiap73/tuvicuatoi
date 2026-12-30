import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/heritage_tokens.dart';

/// Vòng chờ nhẹ: 12 vạch sáng dần quay từng nấc, ~12 nấc mỗi giây.
///
/// Thay cho `CircularProgressIndicator` ở những chỗ có thể chờ lâu (vd. AI luận
/// giải tới một phút). `CircularProgressIndicator` là một hoạt ảnh liên tục nên
/// đòi 60 khung hình mỗi giây suốt thời gian chờ, mà mỗi khung hình Flutter gửi
/// lại cả màn hình sang bộ vẽ; vòng này chỉ phát sinh ~12 khung/giây và chỉ vẽ
/// lại đúng lớp nhỏ của nó. Mắt vẫn thấy một vòng quay rõ ràng (như vòng chờ của
/// iOS). Tự ngừng khi màn hình bị che, khi ứng dụng xuống nền, hoặc khi hệ điều
/// hành bật "giảm chuyển động" (khi đó đứng yên ở một nấc).
class HeritageSpinner extends StatefulWidget {
  const HeritageSpinner({
    this.size = 28,
    this.color = HeritageColors.crimson,
    super.key,
  });

  final double size;
  final Color color;

  @override
  State<HeritageSpinner> createState() => _HeritageSpinnerState();
}

class _HeritageSpinnerState extends State<HeritageSpinner>
    with WidgetsBindingObserver {
  static const _ticks = 12;
  static const _period = Duration(milliseconds: 80);

  final _step = ValueNotifier<int>(0);
  Timer? _timer;
  bool _visible = true;
  bool _inForeground = true;

  @override
  void initState() {
    super.initState();
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _inForeground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = TickerMode.of(context);
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _inForeground = state == AppLifecycleState.resumed;
    _sync();
  }

  void _sync() {
    final run =
        _visible && _inForeground && !MediaQuery.disableAnimationsOf(context);
    if (run) {
      _timer ??= Timer.periodic(
        _period,
        (_) => _step.value = (_step.value + 1) % _ticks,
      );
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _step.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(
          painter: _SpinnerPainter(step: _step, color: widget.color),
        ),
      ),
    ),
  );
}

class _SpinnerPainter extends CustomPainter {
  _SpinnerPainter({required this.step, required this.color})
    : super(repaint: step);

  final ValueNotifier<int> step;
  final Color color;

  static final _brush = Paint()..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    _brush.strokeWidth = r * .22;
    const ticks = _HeritageSpinnerState._ticks;
    final head = step.value;
    for (var i = 0; i < ticks; i++) {
      // Vạch ở "đầu" sáng nhất, các vạch sau nó mờ dần.
      final age = (head - i + ticks) % ticks;
      final alpha = 1 - age / ticks * .85;
      final angle = i / ticks * 2 * math.pi - math.pi / 2;
      final dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        c + dir * (r * .56),
        c + dir * (r * .94),
        _brush..color = color.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) =>
      old.step != step || old.color != color;
}
