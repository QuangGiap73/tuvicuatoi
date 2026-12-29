import 'package:flutter/foundation.dart';

import '../domain/kd_error.dart';

enum KdSavePhase { unsaved, saving, saved, failed }

/// Trạng thái lưu lá quẻ đang xem vào Sổ Quẻ.
@immutable
class KdSaveState {
  const KdSaveState({
    this.phase = KdSavePhase.unsaved,
    this.savedId,
    this.savedWithInterpretation = false,
    this.error,
  });

  final KdSavePhase phase;

  /// Mã trong sổ sau khi lưu; lưu tiếp thì cập nhật cùng mã (không nhân đôi).
  final String? savedId;

  /// Bản đã lưu có kèm bài luận giải.
  final bool savedWithInterpretation;
  final KdException? error;

  bool get saving => phase == KdSavePhase.saving;
  bool get isSaved => savedId != null;

  /// Bài luận giải mới có sau khi lưu: cần cập nhật sổ.
  bool needsUpdate({required bool hasInterpretation}) =>
      isSaved && hasInterpretation && !savedWithInterpretation;

  /// Còn gì chưa lưu (lá quẻ chưa vào sổ, hoặc bài luận mới chưa vào sổ).
  bool hasUnsaved({required bool hasInterpretation}) =>
      !isSaved || needsUpdate(hasInterpretation: hasInterpretation);
}
