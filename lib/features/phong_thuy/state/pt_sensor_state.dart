import 'package:flutter/foundation.dart';

/// Vòng đời của chế độ đo bằng la bàn điện thoại.
enum PtSensorStatus {
  /// Tắt: la bàn chỉ kéo tay.
  off,

  /// Đã bật, chờ mẫu đầu tiên.
  starting,

  /// Đang xoay theo điện thoại.
  live,

  /// Máy không có la bàn hoặc không đọc được: dùng tay.
  unavailable,
}

@immutable
class PtSensorState {
  const PtSensorState({
    this.status = PtSensorStatus.off,
    this.stable = false,
    this.noisy = false,
  });

  final PtSensorStatus status;

  /// Hướng đã đứng yên đủ lâu để khóa.
  final bool stable;

  /// Hệ điều hành báo tín hiệu kém: nên hiệu chuẩn (vẽ hình số 8).
  final bool noisy;

  bool get isLive => status == PtSensorStatus.live;
  bool get isRunning =>
      status == PtSensorStatus.live || status == PtSensorStatus.starting;

  PtSensorState copyWith({PtSensorStatus? status, bool? stable, bool? noisy}) =>
      PtSensorState(
        status: status ?? this.status,
        stable: stable ?? this.stable,
        noisy: noisy ?? this.noisy,
      );

  @override
  bool operator ==(Object other) =>
      other is PtSensorState &&
      other.status == status &&
      other.stable == stable &&
      other.noisy == noisy;

  @override
  int get hashCode => Object.hash(status, stable, noisy);
}
