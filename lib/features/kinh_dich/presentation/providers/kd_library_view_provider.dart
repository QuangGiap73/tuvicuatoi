import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/kd_library_state.dart';

/// Bộ lọc và cách xem của Thư viện 64 quẻ. Giữ khi người dùng đổi tab rồi quay
/// lại (trang Kinh Dịch theo dõi nó), bỏ khi rời trang.
class KdLibraryViewController extends Notifier<KdLibraryView> {
  @override
  KdLibraryView build() => const KdLibraryView();

  void setQuery(String value) {
    if (value.trim() == state.query) return;
    state = state.copyWith(query: value.trim());
  }

  void setPalace(String? palace) => state = palace == null
      ? state.copyWith(clearPalace: true)
      : state.copyWith(palace: palace);

  void setLayout(KdLibraryLayout layout) {
    if (layout != state.layout) state = state.copyWith(layout: layout);
  }

  void toggleLayout() => setLayout(
    state.layout == KdLibraryLayout.grid
        ? KdLibraryLayout.matrix
        : KdLibraryLayout.grid,
  );
}

final kdLibraryViewProvider =
    NotifierProvider.autoDispose<KdLibraryViewController, KdLibraryView>(
      KdLibraryViewController.new,
    );
