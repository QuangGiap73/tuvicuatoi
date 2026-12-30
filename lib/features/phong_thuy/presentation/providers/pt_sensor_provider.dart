import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/pt_heading_source.dart';
import '../../domain/pt_heading_filter.dart';
import '../../state/pt_sensor_state.dart';
import 'pt_hub_provider.dart';
import 'pt_rooms_provider.dart';

/// Đo hướng bằng la bàn điện thoại (mặc định: hướng nhà).
///
/// - Làm mượt bằng trung bình tròn; chỉ đẩy số đo sang `ptMeasureProvider` khi
///   lệch ≥ [publishStepDeg] so với lần trước, nên la bàn không rung và không
///   dựng lại trang liên tục (và `analyze` không bị gọi theo từng nhiễu).
/// - "Ổn định" khi 1 giây gần nhất dao động ≤ 2°; chỉ để báo người dùng, vẫn
///   cho Khóa bất cứ lúc nào.
/// - Tự tắt khi rời phần La Kinh (provider bị hủy) hoặc app xuống nền.
class PtSensorController extends Notifier<PtSensorState> {
  /// Lệch tối thiểu (độ) mới cập nhật số đo.
  static const publishStepDeg = 1.0;

  /// Chờ mẫu đầu tiên tối đa bấy lâu rồi báo "không đọc được".
  static const startTimeout = Duration(seconds: 4);

  /// Sai số (độ) từ hệ điều hành vượt mức này thì nhắc hiệu chuẩn.
  static const noisyAccuracyDeg = 25.0;

  StreamSubscription<PtHeadingSample>? _sub;
  Timer? _startTimer;
  final _smoother = PtHeadingSmoother();
  final _stability = PtHeadingStability();
  double? _published;

  /// Nơi nhận số đo. Bản đo phòng ghi sang phòng đang chọn.
  @protected
  void publish(double heading) =>
      ref.read(ptMeasureProvider.notifier).setFacing(heading);

  @override
  PtSensorState build() {
    final lifecycle = AppLifecycleListener(onHide: stop);
    ref.onDispose(() {
      lifecycle.dispose();
      _release();
    });
    return const PtSensorState();
  }

  /// Bật cảm biến. Không làm gì nếu đang chạy.
  void start() {
    if (state.isRunning) return;
    final stream = ref.read(ptHeadingSourceProvider).watch();
    if (stream == null) {
      state = const PtSensorState(status: PtSensorStatus.unavailable);
      return;
    }
    _smoother.reset();
    _stability.reset();
    _published = null;
    state = const PtSensorState(status: PtSensorStatus.starting);
    _sub = stream.listen(_onSample, onError: (_) => _fail());
    _startTimer = Timer(startTimeout, _fail);
  }

  /// Tắt cảm biến, giữ nguyên số đo hiện có.
  void stop() {
    if (state.status == PtSensorStatus.off) return;
    _release();
    state = const PtSensorState();
  }

  /// Chốt hướng đang đo (chính xác tới 0,1°), rung nhẹ rồi tắt cảm biến.
  void lock() {
    if (!state.isLive) return;
    final v = _smoother.value;
    if (v != null) publish(v);
    HapticFeedback.mediumImpact();
    stop();
  }

  void _onSample(PtHeadingSample s) {
    final heading = s.heading;
    if (heading == null || heading.isNaN) return;
    _startTimer?.cancel();
    _startTimer = null;
    final smooth = _smoother.add(heading);
    final stable = _stability.add(smooth, ref.read(ptClockProvider)());
    final acc = s.accuracy;
    final noisy = acc != null && acc >= noisyAccuracyDeg;
    final last = _published;
    if (last == null || ptAngleDiff(last, smooth).abs() >= publishStepDeg) {
      _published = smooth;
      publish(smooth);
    }
    final next = PtSensorState(
      status: PtSensorStatus.live,
      stable: stable,
      noisy: noisy,
    );
    if (next != state) state = next;
  }

  void _fail() {
    _release();
    state = const PtSensorState(status: PtSensorStatus.unavailable);
  }

  void _release() {
    _startTimer?.cancel();
    _startTimer = null;
    _sub?.cancel();
    _sub = null;
  }
}

final ptSensorProvider =
    NotifierProvider.autoDispose<PtSensorController, PtSensorState>(
      PtSensorController.new,
    );

/// Đo hướng riêng một phòng: cùng bộ lọc, nhưng ghi vào phòng đang chọn nên
/// không làm đổi hướng nhà. Tách provider riêng để đổi phần là cảm biến của
/// phần cũ tự tắt.
class PtRoomSensorController extends PtSensorController {
  @override
  void publish(double heading) =>
      ref.read(ptRoomsProvider.notifier).setDegree(heading);
}

final ptRoomSensorProvider =
    NotifierProvider.autoDispose<PtRoomSensorController, PtSensorState>(
      PtRoomSensorController.new,
    );
