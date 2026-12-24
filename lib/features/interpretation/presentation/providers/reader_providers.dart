import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/interpretation_models.dart';
import '../../domain/interpretation_section_content_resolver.dart';
import '../../domain/reading_article.dart';
import '../../domain/reading_catalog_view.dart';
import '../controllers/interpretation_controller.dart';
import '../state/interpretation_catalog_state.dart';
import '../state/reader_view.dart';
import '../state/reading_status.dart';

/// Mục đang đọc, định danh bằng (nhóm, mã mục) để tra lại bản mới nhất từ
/// danh mục mỗi khi trạng thái mở khóa đổi.
typedef ReaderSectionKey = ({String group, String slug});

class ReaderSectionController extends Notifier<ReaderSectionKey?> {
  @override
  ReaderSectionKey? build() => null;

  void open(ReadingSection section) =>
      state = (group: section.groupSlug, slug: section.sectionSlug);

  /// Mở theo mã mục khi chưa biết nhóm hoặc danh mục chưa tải xong (vd. từ
  /// bảng "Soi cung" trên Thiên Bàn). Màn đọc chờ danh mục rồi tự khớp mục.
  void openSlug(String slug) => state = (group: '', slug: slug);

  void clear() => state = null;
}

final readerSectionKeyProvider =
    NotifierProvider<ReaderSectionController, ReaderSectionKey?>(
      ReaderSectionController.new,
    );

const _resolver = InterpretationSectionContentResolver();

/// Đã chọn mục nhưng danh mục chưa về (đang tải): màn đọc hiện "đang tải"
/// thay vì báo không tìm thấy.
final readerAwaitingCatalogProvider = Provider.autoDispose<bool>((ref) {
  final key = ref.watch(readerSectionKeyProvider);
  if (key == null) return false;
  return ref.watch(
    interpretationControllerProvider.select(
      (s) =>
          _find(s.sections, key) == null &&
          (s.sections.isEmpty && (s.isLoadingSections || s.isLoadingChart)),
    ),
  );
});

/// Giao diện của mục đang đọc; `null` khi chưa chọn mục hoặc mục không còn
/// trong danh mục.
final readerViewProvider = Provider.autoDispose<ReaderView?>((ref) {
  final key = ref.watch(readerSectionKeyProvider);
  if (key == null) return null;
  final raw = ref.watch(
    interpretationControllerProvider.select((s) {
      final section = _find(s.sections, key);
      if (section == null) return null;
      return (
        section: section,
        sections: s.sections,
        status: ReadingStatus.statusFor(s, section),
        mode: s.mode,
        interpretation: s.interpretation,
        chartData: s.context?.chartData,
        loading: s.isLoadingInterpretation,
      );
    }),
  );
  if (raw == null) return null;

  final section = raw.section;
  final content = _resolver.resolve(
    section: section,
    interpretation: raw.interpretation ?? const InterpretationData(),
    chartData: raw.chartData ?? const {},
  );
  final unlocked = raw.status == UnlockStatus.unlocked;
  final text = unlocked ? content.displayContent : content.preview;
  final phase = unlocked
      ? (text.trim().isEmpty ? ReaderPhase.empty : ReaderPhase.ready)
      : raw.status == UnlockStatus.syncing
      ? (raw.loading ? ReaderPhase.loading : ReaderPhase.syncing)
      : ReaderPhase.locked;

  final tab = InterpretationCatalogState.tabForSection(section);
  final group = [
    for (final s in raw.sections)
      if (InterpretationCatalogState.tabForSection(s) == tab) s,
  ];
  final index = group.indexWhere(
    (s) =>
        s.groupSlug == section.groupSlug &&
        s.sectionSlug == section.sectionSlug,
  );
  return ReaderView(
    section: section,
    phase: phase,
    mode: raw.mode,
    article: ReadingArticle.parse(text, sectionTitle: section.title),
    eyebrow: tab.heading,
    stars:
        palaceStarChips(raw.chartData ?? const {})[section.sectionSlug] ??
        const [],
    previous: index > 0 ? group[index - 1] : null,
    next: index >= 0 && index < group.length - 1 ? group[index + 1] : null,
  );
});

ReadingSection? _find(List<ReadingSection> sections, ReaderSectionKey key) {
  for (final section in sections) {
    if (section.sectionSlug == key.slug &&
        (key.group.isEmpty || section.groupSlug == key.group)) {
      return section;
    }
  }
  return null;
}
