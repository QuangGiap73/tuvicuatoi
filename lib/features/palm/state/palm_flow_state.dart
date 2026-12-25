import 'package:flutter/foundation.dart';

import '../data/palm_repository.dart';
import '../domain/palm_analysis.dart';
import '../domain/palm_enums.dart';
import '../domain/palm_error.dart';
import '../domain/palm_reading.dart';

/// Ba bước của nghi lễ quét, theo thứ tự chạy.
enum PalmStep {
  /// Tải ảnh lên, máy chủ cắt vùng lòng bàn tay và nhận ra tay trái/phải.
  upload('Tải ảnh & định vị bàn tay'),

  /// Mạng nơ-ron tách 4 đường Tam Tài.
  analyze('Tách 4 đường Tam Tài (U-Net)'),

  /// AI luận giải 16 hồi.
  interpret('Tổng hợp 16 hồi Nhân Tướng Học');

  const PalmStep(this.title);

  final String title;
}

enum PalmFlowPhase { idle, running, done, failed }

/// Kết quả trọn vẹn của một lần quét.
@immutable
class PalmScanResult {
  const PalmScanResult({
    required this.upload,
    required this.analysis,
    required this.reading,
    required this.profile,
  });

  final PalmUpload upload;
  final PalmAnalysis analysis;
  final PalmReading reading;

  /// Thông tin đã gửi đi (giới tính, tay, ngày sinh).
  final PalmProfile profile;

  String get scanId => upload.scanId;

  PalmHand get hand => profile.hand;

  /// Tay đang xem là Tiên Thiên hay Hậu Thiên theo "Nam Tả Nữ Hữu".
  String get handNature => handNatureLabel(profile.gender, profile.hand);
}

@immutable
class PalmFlowState {
  const PalmFlowState({
    this.phase = PalmFlowPhase.idle,
    this.step = PalmStep.upload,
    this.took = const {},
    this.error,
    this.result,
  });

  final PalmFlowPhase phase;

  /// Bước đang chạy (hoặc bước vừa lỗi).
  final PalmStep step;

  /// Thời gian đã chạy xong của từng bước.
  final Map<PalmStep, Duration> took;
  final PalmException? error;
  final PalmScanResult? result;

  bool get running => phase == PalmFlowPhase.running;
  bool get done => phase == PalmFlowPhase.done;
  bool get failed => phase == PalmFlowPhase.failed;

  PalmFlowState copyWith({
    PalmFlowPhase? phase,
    PalmStep? step,
    Map<PalmStep, Duration>? took,
    PalmException? error,
    bool clearError = false,
    PalmScanResult? result,
  }) => PalmFlowState(
    phase: phase ?? this.phase,
    step: step ?? this.step,
    took: took ?? this.took,
    error: clearError ? null : error ?? this.error,
    result: result ?? this.result,
  );
}
