import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../daily_fortune/data/daily_fortune_repository.dart';
import '../../../daily_fortune/domain/daily_fortune.dart';
import '../../../daily_fortune/domain/hour_branch.dart';
import 'home_clock.dart';

/// Lịch của hôm nay (âm lịch, can chi, giờ Hoàng Đạo) từ API. Tự tải lại khi
/// qua nửa đêm vì phụ thuộc [homeDayProvider].
class HomeTodayController extends AsyncNotifier<DailyFortune> {
  @override
  Future<DailyFortune> build() {
    final day = ref.watch(homeDayProvider);
    final token = CancelToken();
    ref.onDispose(token.cancel);
    return ref
        .read(dailyFortuneRepositoryProvider)
        .getCalendar(date: day, cancelToken: token);
  }
}

final homeTodayProvider =
    AsyncNotifierProvider<HomeTodayController, DailyFortune>(
      HomeTodayController.new,
    );

/// Chuỗi "12/11 ÂL" cho dòng chào; null khi chưa có dữ liệu.
final homeLunarLabelProvider = Provider<String?>((ref) {
  return ref.watch(
    homeTodayProvider.select((today) {
      final calendar = today.asData?.value.calendar;
      return calendar == null
          ? null
          : '${calendar.lunarDay}/${calendar.lunarMonth} ÂL';
    }),
  );
});

/// Can chi của ngày hôm nay.
final homeCanChiDayProvider = Provider<String?>((ref) {
  return ref.watch(
    homeTodayProvider.select((today) => today.asData?.value.canChiDay),
  );
});

/// Các canh giờ Hoàng Đạo của hôm nay.
final homeAuspiciousBranchesProvider = Provider<Set<HourBranch>>((ref) {
  final today = ref.watch(homeTodayProvider).asData?.value;
  if (today == null) return const {};
  final result = <HourBranch>{};
  for (final hour in today.calendar.hours) {
    if (!hour.isAuspicious) continue;
    final branch = HourBranch.tryParse(hour.branch);
    if (branch != null) result.add(branch);
  }
  return result;
});
