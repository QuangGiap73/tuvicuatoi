import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/interpretation_models.dart';
import '../../domain/reading_catalog_view.dart';
import '../controllers/interpretation_controller.dart';
import '../state/interpretation_catalog_state.dart';
import '../state/interpretation_state.dart';
import '../state/reading_status.dart';

/// Các provider của mục lục luận giải (TV-03). Mỗi provider chỉ đọc đúng phần
/// state nó cần bằng `select`, nên việc đổi nhóm, mở khóa một mục hay tải xong
/// nội dung chỉ dựng lại những widget thật sự bị ảnh hưởng.

final readingSelectedTabProvider = Provider<InterpretationTab>(
  (ref) =>
      ref.watch(interpretationControllerProvider.select((s) => s.selectedTab)),
);

final _sectionsProvider = Provider<List<ReadingSection>>(
  (ref) =>
      ref.watch(interpretationControllerProvider.select((s) => s.sections)),
);

/// Số mục của từng nhóm (nhãn chip).
final readingTabCountsProvider = Provider<Map<InterpretationTab, int>>((ref) {
  final counts = {for (final tab in InterpretationTab.values) tab: 0};
  for (final section in ref.watch(_sectionsProvider)) {
    final tab = InterpretationCatalogState.tabForSection(section);
    counts[tab] = counts[tab]! + 1;
  }
  return Map.unmodifiable(counts);
});

/// Các mục của nhóm đang chọn.
final readingTabSectionsProvider = Provider<List<ReadingSection>>((ref) {
  final tab = ref.watch(readingSelectedTabProvider);
  return ref
      .watch(_sectionsProvider)
      .where(
        (section) => InterpretationCatalogState.tabForSection(section) == tab,
      )
      .toList(growable: false);
});

/// "Đã mở x / 35 mục".
final readingProgressProvider = Provider<ReadingProgress>((ref) {
  final counts = ref.watch(
    interpretationControllerProvider.select(
      (s) => (
        opened: s.sections.where((x) => ReadingStatus.isUnlocked(s, x)).length,
        total: s.sections.length,
      ),
    ),
  );
  return ReadingProgress(opened: counts.opened, total: counts.total);
});

/// Gói "Mở trọn bộ": số mục còn khóa, chi phí và việc đang bận.
typedef ReadingBundle = ({int lockedCount, int cost, bool busy});

final readingBundleProvider = Provider<ReadingBundle>(
  (ref) => ref.watch(
    interpretationControllerProvider.select((s) {
      var locked = 0;
      var sum = 0;
      for (final section in s.sections) {
        if (!ReadingStatus.canPurchase(s, section)) continue;
        locked++;
        sum += section.coinCost;
      }
      final backendCost = s.catalog?.pricing.remainingBundleCost ?? 0;
      return (
        lockedCount: locked,
        cost: backendCost > 0 ? backendCost : sum,
        busy: _isBusy(s),
      );
    }),
  ),
);

bool _isBusy(InterpretationState s) =>
    s.isLoadingSections ||
    s.isLoadingUnlocks ||
    s.unlockStatusBySection.values.any(
      (status) => status == UnlockStatus.submitting,
    );

/// Mua 1 mục mở được cả hai chế độ đọc (lời nhắn dưới thanh tiến độ).
final readingBuyOneGetBothProvider = Provider<bool>(
  (ref) => ref.watch(
    interpretationControllerProvider.select(
      (s) => s.catalog?.pricing.buyOneGetBothModes == true,
    ),
  ),
);

/// Dòng chính tinh của 12 cung, chỉ tính lại khi dữ liệu lá số đổi.
final readingPalaceLinesProvider = Provider<Map<String, String>>((ref) {
  final chartData = ref.watch(
    interpretationControllerProvider.select((s) => s.context?.chartData),
  );
  return palaceStarLines(chartData ?? const {});
});

/// Trạng thái từng thẻ mục; mỗi thẻ `select` riêng trạng thái của chính nó.
final readingCardStatusProvider = Provider.autoDispose
    .family<UnlockStatus, ReadingSection>(
      (ref, section) => ref.watch(
        interpretationControllerProvider.select(
          (s) => ReadingStatus.statusFor(s, section),
        ),
      ),
    );

/// Bước hiển thị của cả trang: quyết định hiện mục lục hay thông báo.
enum ReadingStage { missingChart, loadingChart, chartUnavailable, ready }

typedef ReadingPageView = ({
  ReadingStage stage,
  bool isSaved,
  bool isSaving,
  bool isLoadingSections,
  bool hasSections,
  String? error,
});

final readingPageViewProvider = Provider<ReadingPageView>(
  (ref) => ref.watch(
    interpretationControllerProvider.select((s) {
      final chart = s.context;
      final stage = chart == null
          ? ReadingStage.missingChart
          : s.isLoadingChart
          ? ReadingStage.loadingChart
          : chart.chartData.isEmpty && !chart.isSaved
          ? ReadingStage.chartUnavailable
          : ReadingStage.ready;
      return (
        stage: stage,
        isSaved: chart?.isSaved == true,
        isSaving: s.isSavingChart,
        isLoadingSections: s.isLoadingSections,
        hasSections: s.sections.isNotEmpty,
        error: s.errorMessage,
      );
    }),
  ),
);
