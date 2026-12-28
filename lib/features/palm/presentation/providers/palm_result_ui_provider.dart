import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/palm_analysis.dart';
import '../../domain/palm_enums.dart';
import '../../state/palm_result_ui_state.dart';

/// Lựa chọn trên màn kết quả. Tự huỷ khi rời màn nên lần mở sau bắt đầu lại từ
/// chủ đề đầu.
class PalmResultUi extends Notifier<PalmResultUiState> {
  @override
  PalmResultUiState build() => const PalmResultUiState();

  void selectTheme(PalmThemeCode code) {
    if (code != state.theme) state = state.copyWith(theme: code);
  }

  void selectChapter(PalmThemeCode code, int index) {
    if (state.chapterOf(code) == index) return;
    state = state.copyWith(chapterIndex: {...state.chapterIndex, code: index});
  }

  /// Chạm đường đang sáng thì tắt, chạm đường khác thì chuyển sang đường đó.
  /// Bật một đường từ lớp "Ảnh Gốc" thì đưa về lớp phân tích (đường chỉ hiện
  /// ở các lớp có nét vẽ).
  void toggleLine(PalmLineCode code) {
    state = state.line == code
        ? state.copyWith(clearLine: true)
        : state.copyWith(
            line: code,
            layer: state.layer == PalmMapLayer.original
                ? PalmMapLayer.analysis
                : state.layer,
          );
  }

  void clearLine() {
    if (state.line != null) state = state.copyWith(clearLine: true);
  }

  void setLayer(PalmMapLayer layer) {
    if (layer == state.layer) return;
    state = state.copyWith(
      layer: layer,
      clearLine: layer == PalmMapLayer.original,
    );
  }
}

final palmResultUiProvider =
    NotifierProvider.autoDispose<PalmResultUi, PalmResultUiState>(
      PalmResultUi.new,
    );
