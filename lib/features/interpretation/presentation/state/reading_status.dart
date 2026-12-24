import '../../domain/interpretation_models.dart';
import '../../domain/interpretation_section_content_resolver.dart';
import '../../domain/section_content.dart';
import 'interpretation_state.dart';

/// Quyền đọc và trạng thái mở khóa của một mục, tính thuần từ
/// [InterpretationState]. Controller và giao diện cùng dùng một nguồn này để
/// thẻ mục lục (qua `select`) không bao giờ lệch với luồng mở khóa.
abstract final class ReadingStatus {
  static const _resolver = InterpretationSectionContentResolver();

  static ReadingSectionKey? keyFor(
    InterpretationState state,
    ReadingSection section,
  ) {
    final chartId = state.context?.chartId;
    if (chartId == null) return null;
    return ReadingSectionKey(
      chartId: chartId,
      mode: state.mode,
      groupSlug: section.groupSlug,
      sectionSlug: section.sectionSlug,
    );
  }

  /// Quyền đọc đã được máy chủ xác nhận (chưa chắc nội dung đã về máy).
  static bool isUnlocked(InterpretationState state, ReadingSection section) {
    if (section.isFree ||
        section.isUnlocked ||
        state.catalog?.allUnlocked == true) {
      return true;
    }
    final key = keyFor(state, section);
    return key != null && state.canonicalUnlockedKeys.contains(key);
  }

  static bool hasReadableContent(
    InterpretationState state,
    ReadingSection section,
  ) {
    final interpretation = state.interpretation;
    final chartData = state.context?.chartData;
    if (interpretation == null || chartData == null) return false;
    final content = _resolver.resolve(
      section: section,
      interpretation: interpretation,
      chartData: chartData,
    );
    return content.fullContent?.trim().isNotEmpty == true &&
        !content.isLockedTeaser &&
        !content.isFallback &&
        content.source != ContentSource.catalogSummary &&
        content.source != ContentSource.unavailable;
  }

  static UnlockStatus statusFor(
    InterpretationState state,
    ReadingSection section,
  ) {
    final key = keyFor(state, section);
    final tracked = key == null ? null : state.unlockStatusBySection[key.value];
    if (tracked == UnlockStatus.confirming ||
        tracked == UnlockStatus.submitting ||
        tracked == UnlockStatus.syncing) {
      return tracked!;
    }
    if (isUnlocked(state, section)) {
      return hasReadableContent(state, section)
          ? UnlockStatus.unlocked
          : UnlockStatus.syncing;
    }
    return key == null ? UnlockStatus.idle : tracked ?? UnlockStatus.idle;
  }

  /// Còn mua được (chưa mở, chưa có giao dịch đang chạy). Cùng kết quả với
  /// `statusFor` nhưng không phải phân giải nội dung bài, nên rẻ khi duyệt cả
  /// 35 mục sau mỗi lần state đổi.
  static bool canPurchase(InterpretationState state, ReadingSection section) {
    if (section.isFree || isUnlocked(state, section)) return false;
    final key = keyFor(state, section);
    final tracked = key == null ? null : state.unlockStatusBySection[key.value];
    return tracked != UnlockStatus.confirming &&
        tracked != UnlockStatus.submitting &&
        tracked != UnlockStatus.syncing &&
        tracked != UnlockStatus.unlocked;
  }
}
