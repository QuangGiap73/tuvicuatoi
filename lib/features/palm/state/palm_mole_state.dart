import 'package:flutter/foundation.dart';

import '../domain/palm_mole.dart';

enum PalmMolePhase {
  /// Đang chấm / chỉnh nốt.
  editing,

  /// Đang chờ máy chủ luận giải.
  analyzing,

  /// Có kết quả mới (chờ màn hình mở trang kết quả).
  done,

  /// Phân tích hoặc xoá bị lỗi; vẫn chỉnh sửa và thử lại được.
  error,
}

@immutable
class PalmMoleState {
  const PalmMoleState({
    this.pins = const [],
    this.selectedId,
    this.phase = PalmMolePhase.editing,
    this.analysis,
    this.message,
    this.changedSinceAnalysis = false,
  });

  final List<PalmMolePin> pins;

  /// Nốt đang chọn (viền sáng trên ảnh).
  final String? selectedId;
  final PalmMolePhase phase;

  /// Kết quả đã có (vừa phân tích hoặc đã lưu từ trước).
  final PalmMoleAnalysis? analysis;
  final String? message;

  /// Người dùng đã sửa ghim sau lần phân tích gần nhất.
  final bool changedSinceAnalysis;

  bool get isAnalyzing => phase == PalmMolePhase.analyzing;
  bool get isFull => pins.length >= palmMaxMoles;
  bool get canAnalyze => pins.isNotEmpty && !isAnalyzing;

  PalmMolePin? pinById(String? id) {
    for (final p in pins) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Số thứ tự hiển thị (bắt đầu từ 1) của nốt [id].
  int numberOf(String id) => pins.indexWhere((p) => p.id == id) + 1;

  PalmMoleState copyWith({
    List<PalmMolePin>? pins,
    String? selectedId,
    bool clearSelected = false,
    PalmMolePhase? phase,
    PalmMoleAnalysis? analysis,
    bool clearAnalysis = false,
    String? message,
    bool clearMessage = false,
    bool? changedSinceAnalysis,
  }) => PalmMoleState(
    pins: pins ?? this.pins,
    selectedId: clearSelected ? null : selectedId ?? this.selectedId,
    phase: phase ?? this.phase,
    analysis: clearAnalysis ? null : analysis ?? this.analysis,
    message: clearMessage ? null : message ?? this.message,
    changedSinceAnalysis: changedSinceAnalysis ?? this.changedSinceAnalysis,
  );
}
