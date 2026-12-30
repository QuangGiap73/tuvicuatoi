import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../assets/heritage_art.dart';
import '../../settings/app_settings_controller.dart';

/// Cánh hoa sen rơi nhẹ phủ lên màn hình.
///
/// Mô phỏng `initPaintedPetals` của prototype v15: 14 cánh, rơi chậm, trôi
/// ngang theo sóng sin, xoay và lật 3D. Vẽ bằng một `CustomPainter` điều khiển
/// bởi bộ hẹn giờ, không dựng lại widget mỗi khung hình.
///
/// Tiết kiệm pin và GPU: chỉ cập nhật 30 khung/giây, và mỗi đợt chỉ rơi
/// [sessionSeconds] giây rồi mờ dần và dừng hẳn (không còn vẽ gì nữa). Đợt mới
/// bắt đầu khi tab/route hiển thị trở lại. Tự dừng khi [enabled] là `false`,
/// khi ứng dụng xuống nền, hoặc khi hệ điều hành bật "giảm chuyển động".
///
/// Vì sao dùng `Timer` mà không dùng `Ticker`: `Ticker` đòi một khung hình ở
/// MỌI nhịp màn hình (60/giây), và mỗi khung hình đó Flutter gửi lại cả cảnh
/// sang bộ vẽ dù cánh hoa bỏ qua một nửa số nhịp. Đo trên máy ảo: trang đứng yên
/// mà vẫn ~46–50 khung/giây. Hẹn giờ 33 ms thì chỉ phát sinh khung hình khi
/// cánh hoa thật sự dịch chuyển, tức ~30/giây.
class FallingPetals extends ConsumerStatefulWidget {
  const FallingPetals({
    this.enabled = true,
    this.onDarkBackground = false,
    this.count = 10,
    this.sessionSeconds = 14,
    super.key,
  });

  final bool enabled;

  /// Nền tối: giảm độ mờ cánh hoa (65% thay vì 85%).
  final bool onDarkBackground;
  final int count;

  /// Thời gian rơi của mỗi đợt trước khi mờ dần và dừng.
  final double sessionSeconds;

  @override
  ConsumerState<FallingPetals> createState() => _FallingPetalsState();
}

class _FallingPetalsState extends ConsumerState<FallingPetals>
    with WidgetsBindingObserver {
  late final _PetalField _field;
  Timer? _timer;
  bool _tickerEnabled = true;
  bool _inForeground = true;
  late bool _prefEnabled;
  bool _sessionOver = false;
  double _sessionTime = 0;

  static const _fadeSeconds = 1.2;

  /// 30 khung/giây: chuyển động chậm nên mắt không phân biệt được với 60, nhưng
  /// GPU và pin nhẹ đi một nửa.
  static const _period = Duration(milliseconds: 33);
  static const _dt = 33 / 1000;

  @override
  void initState() {
    super.initState();
    _field = _PetalField(widget.count);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _inForeground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    // Công tắc "Hiệu ứng cánh hoa sen rơi" ở Cài đặt ứng dụng.
    _prefEnabled = ref.read(petalsEnabledProvider);
    ref.listenManual(petalsEnabledProvider, (_, enabled) {
      if (!mounted) return;
      _prefEnabled = enabled;
      if (enabled) _restartSession();
      _syncTimer();
      setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Tab/route hiển thị trở lại (TickerMode bật) thì bắt đầu một đợt mới.
    final enabled = TickerMode.of(context);
    if (enabled && !_tickerEnabled) _restartSession();
    _tickerEnabled = enabled;
    _syncTimer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Xuống nền thì ngừng hẳn: hẹn giờ vẫn chạy khi không có khung hình nào.
    _inForeground = state == AppLifecycleState.resumed;
    _syncTimer();
  }

  void _restartSession() {
    _sessionOver = false;
    _sessionTime = 0;
    _field.fade = 1;
  }

  @override
  void didUpdateWidget(FallingPetals old) {
    super.didUpdateWidget(old);
    if (old.count != widget.count) _field.resize(widget.count);
    _syncTimer();
  }

  bool get _active =>
      widget.enabled &&
      _prefEnabled &&
      !MediaQuery.disableAnimationsOf(context);

  void _syncTimer() {
    final run = _active && _tickerEnabled && _inForeground && !_sessionOver;
    if (run) {
      _timer ??= Timer.periodic(_period, _onTick);
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _onTick(Timer timer) {
    _sessionTime += _dt;
    final overtime = _sessionTime - widget.sessionSeconds;
    if (overtime > 0) {
      _field.fade = (1 - overtime / _fadeSeconds).clamp(0.0, 1.0);
      if (_field.fade <= 0) {
        _sessionOver = true;
        _syncTimer();
        _field.clear();
        return;
      }
    }
    // Quy đổi về "số khung 60fps" để tốc độ không phụ thuộc nhịp hẹn giờ.
    _field.step(_dt * 60);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_active) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, constraints) {
            _field.bounds = constraints.biggest;
            return CustomPaint(
              size: Size.infinite,
              painter: _PetalPainter(
                _field,
                opacityScale: widget.onDarkBackground ? .65 : .85,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Petal {
  _Petal(math.Random random, int index, Size bounds)
    : x = random.nextDouble() * bounds.width,
      y = random.nextDouble() * bounds.height,
      vy = .34 + random.nextDouble() * .42,
      vx = -.14 + random.nextDouble() * .32,
      size = 14 + random.nextDouble() * 12,
      rotation = random.nextDouble() * math.pi * 2,
      spin = (random.nextDouble() - .5) * .02,
      flip = random.nextDouble() * math.pi * 2,
      flipSpeed = .018 + random.nextDouble() * .022,
      sway = .25 + random.nextDouble() * .42,
      phase = random.nextDouble() * math.pi * 2,
      imageIndex = index % HeritageArt.petals.length,
      alpha = .58 + random.nextDouble() * .3;

  double x, y, rotation, flip;
  final double vy, vx, size, spin, flipSpeed, sway, phase, alpha;
  final int imageIndex;
}

class _PetalField extends ChangeNotifier {
  _PetalField(this._count);

  final _random = math.Random();
  int _count;
  List<_Petal> petals = const [];

  /// Hệ số mờ dần cuối đợt (1 = rõ hoàn toàn).
  double fade = 1;
  Size _bounds = Size.zero;
  double _time = 0;

  set bounds(Size value) {
    if (value == _bounds || value.isEmpty) return;
    final first = _bounds.isEmpty;
    _bounds = value;
    // Rải cánh hoa lần đầu có kích thước; đổi cỡ sau đó thì giữ nguyên.
    if (first) _populate();
  }

  void resize(int count) {
    _count = count;
    if (!_bounds.isEmpty) _populate();
  }

  void _populate() =>
      petals = [for (var i = 0; i < _count; i++) _Petal(_random, i, _bounds)];

  void clear() {
    fade = 0;
    notifyListeners();
  }

  void step(double frames) {
    if (petals.isEmpty) return;
    _time += .016 * frames;
    final w = _bounds.width, h = _bounds.height;
    for (final p in petals) {
      p.y += p.vy * frames;
      p.x += (p.vx + math.sin(_time * 1.3 + p.phase) * p.sway) * frames;
      p.rotation += p.spin * frames;
      p.flip += p.flipSpeed * frames;
      if (p.y > h + 22) {
        p.y = -20;
        p.x = _random.nextDouble() * w;
      }
      if (p.x > w + 22) p.x = -18;
      if (p.x < -22) p.x = w + 18;
    }
    notifyListeners();
  }
}

class _PetalPainter extends CustomPainter {
  _PetalPainter(this.field, {required this.opacityScale})
    : super(repaint: field);

  final _PetalField field;
  final double opacityScale;
  final _paint = Paint()..filterQuality = FilterQuality.medium;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in field.petals) {
      final ui.Image? image = HeritageArt.image(
        HeritageArt.petals[p.imageIndex],
      );
      if (image == null) continue;
      final aspect = image.height / image.width;
      final w = p.size;
      final h = p.size * aspect;
      _paint.color = Color.fromRGBO(
        255,
        255,
        255,
        p.alpha * opacityScale * field.fade,
      );
      canvas
        ..save()
        ..translate(p.x, p.y)
        ..rotate(p.rotation)
        // Co dọc theo |cos| tạo cảm giác cánh hoa lật 3D, tối thiểu 0.28.
        ..scale(1, math.max(.28, math.cos(p.flip).abs()))
        ..drawImageRect(
          image,
          Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
          Rect.fromLTWH(-w / 2, -h / 2, w, h),
          _paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_PetalPainter old) =>
      old.field != field || old.opacityScale != opacityScale;
}
