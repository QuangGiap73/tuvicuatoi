import 'package:flutter/foundation.dart';

import '../domain/palm_analysis.dart';
import '../domain/palm_enums.dart';

/// Lớp hiển thị trên ảnh bàn tay.
enum PalmMapLayer {
  /// Ảnh kèm 4 đường chỉ tay AI tách ra.
  analysis('Lớp Phân Tích'),

  /// Ảnh gốc, không vẽ gì thêm.
  original('Ảnh Gốc'),

  /// Đặt cạnh tay còn lại để so sánh.
  dual('So Sánh 2 Tay');

  const PalmMapLayer(this.label);

  final String label;
}

/// Lựa chọn của người dùng trên màn kết quả (chủ đề, hồi, đường đang sáng).
@immutable
class PalmResultUiState {
  const PalmResultUiState({
    this.theme = PalmThemeCode.personality,
    this.chapterIndex = const {},
    this.line,
    this.layer = PalmMapLayer.analysis,
  });

  final PalmThemeCode theme;

  /// Hồi đang xem của từng chủ đề (mặc định hồi đầu).
  final Map<PalmThemeCode, int> chapterIndex;

  /// Đường đang được làm sáng (`null`: không đường nào).
  final PalmLineCode? line;
  final PalmMapLayer layer;

  int chapterOf(PalmThemeCode code) => chapterIndex[code] ?? 0;

  PalmResultUiState copyWith({
    PalmThemeCode? theme,
    Map<PalmThemeCode, int>? chapterIndex,
    PalmLineCode? line,
    bool clearLine = false,
    PalmMapLayer? layer,
  }) => PalmResultUiState(
    theme: theme ?? this.theme,
    chapterIndex: chapterIndex ?? this.chapterIndex,
    line: clearLine ? null : line ?? this.line,
    layer: layer ?? this.layer,
  );
}
