import 'package:flutter/foundation.dart';

import '../../domain/interpretation_models.dart';
import '../../domain/reading_article.dart';

/// Màn đọc đang ở giai đoạn nào.
enum ReaderPhase {
  /// Đang tải bài luận giải.
  loading,

  /// Đã có quyền đọc nhưng nội dung đầy đủ chưa về máy.
  syncing,

  /// Chưa mở khóa: chỉ có đoạn xem trước.
  locked,

  /// Máy chủ không có nội dung cho mục này.
  empty,

  /// Đọc được toàn bài.
  ready,
}

/// Mọi thứ màn đọc cần để vẽ một mục. Có `==` theo giá trị nên provider chỉ
/// báo đổi khi nội dung hiển thị thật sự đổi.
@immutable
class ReaderView {
  const ReaderView({
    required this.section,
    required this.phase,
    required this.mode,
    required this.article,
    required this.eyebrow,
    required this.stars,
    required this.previous,
    required this.next,
  });

  final ReadingSection section;
  final ReaderPhase phase;
  final InterpretationMode mode;

  /// Bài đầy đủ ([ReaderPhase.ready]) hoặc đoạn xem trước ([ReaderPhase.locked]).
  final ReadingArticle article;

  /// Nhãn nhóm viết hoa, vd. "12 CUNG".
  final String eyebrow;

  /// Chính tinh của cung (rỗng với mục không phải cung).
  final List<String> stars;
  final ReadingSection? previous;
  final ReadingSection? next;

  @override
  bool operator ==(Object other) =>
      other is ReaderView &&
      identical(other.section, section) &&
      other.phase == phase &&
      other.mode == mode &&
      other.article == article &&
      other.eyebrow == eyebrow &&
      listEquals(other.stars, stars) &&
      identical(other.previous, previous) &&
      identical(other.next, next);

  @override
  int get hashCode => Object.hash(
    identityHashCode(section),
    phase,
    mode,
    article,
    eyebrow,
    Object.hashAll(stars),
    identityHashCode(previous),
    identityHashCode(next),
  );
}
