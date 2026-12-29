import 'package:flutter/foundation.dart';

/// Cách xem Thư viện 64 quẻ: lưới thẻ 2 cột hoặc ma trận 8×8.
enum KdLibraryLayout { grid, matrix }

/// Từ khóa, cung và cách xem đang chọn của Thư viện 64 quẻ.
@immutable
class KdLibraryView {
  const KdLibraryView({
    this.query = '',
    this.palace,
    this.layout = KdLibraryLayout.grid,
  });

  final String query;

  /// Tên cung ("Càn"…) hoặc `null` = cả 8 cung.
  final String? palace;
  final KdLibraryLayout layout;

  bool get isFiltering => query.trim().isNotEmpty || palace != null;

  KdLibraryView copyWith({
    String? query,
    String? palace,
    bool clearPalace = false,
    KdLibraryLayout? layout,
  }) => KdLibraryView(
    query: query ?? this.query,
    palace: clearPalace ? null : (palace ?? this.palace),
    layout: layout ?? this.layout,
  );
}
