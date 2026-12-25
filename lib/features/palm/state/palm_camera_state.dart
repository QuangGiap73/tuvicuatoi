import 'package:flutter/foundation.dart';

import '../data/palm_camera.dart';

enum PalmCameraStatus {
  /// Đang mở camera / chờ cấp quyền.
  starting,
  ready,

  /// Đã đóng camera để đỡ nóng máy (ẩn app hoặc để yên lâu).
  paused,
  denied,
  unavailable,
  failed,
}

@immutable
class PalmCameraState {
  const PalmCameraState({
    this.status = PalmCameraStatus.starting,
    this.lens = PalmLens.back,
    this.lenses = const {},
    this.session,
    this.torchOn = false,
    this.counting = false,
    this.capturing = false,
    this.flipped = false,
  });

  final PalmCameraStatus status;
  final PalmLens lens;
  final Set<PalmLens> lenses;

  /// Phiên camera đang mở (chỉ có khi [status] là `ready`).
  final PalmCameraSession? session;
  final bool torchOn;

  /// Đang đếm 1,5 giây trước khi chụp.
  final bool counting;
  final bool capturing;

  /// Khung bàn tay hiển thị lật ngang (để hợp với tay trái hoặc tay phải).
  final bool flipped;

  bool get ready => status == PalmCameraStatus.ready;
  bool get busy => counting || capturing;
  bool get canSwitchLens => lenses.length > 1;

  PalmCameraState copyWith({
    PalmCameraStatus? status,
    PalmLens? lens,
    Set<PalmLens>? lenses,
    PalmCameraSession? session,
    bool clearSession = false,
    bool? torchOn,
    bool? counting,
    bool? capturing,
    bool? flipped,
  }) => PalmCameraState(
    status: status ?? this.status,
    lens: lens ?? this.lens,
    lenses: lenses ?? this.lenses,
    session: clearSession ? null : session ?? this.session,
    torchOn: torchOn ?? this.torchOn,
    counting: counting ?? this.counting,
    capturing: capturing ?? this.capturing,
    flipped: flipped ?? this.flipped,
  );
}
