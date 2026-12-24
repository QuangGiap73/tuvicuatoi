import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/home_rhythm.dart';
import '../../../daily_fortune/domain/hour_branch.dart';

/// Đồng hồ duy nhất của Trang chủ. Không tick theo giây: chỉ có một `Timer`
/// đặt đúng vào mốc đổi gần nhất (đổi canh giờ, đổi nhịp, qua nửa đêm) nên
/// máy không thức dậy liên tục và widget chỉ dựng lại khi thật sự có đổi.
class HomeClock extends Notifier<DateTime> {
  Timer? _timer;

  @override
  DateTime build() {
    ref.onDispose(() => _timer?.cancel());
    final now = DateTime.now();
    _schedule(now);
    return now;
  }

  /// Gọi khi app trở lại foreground: timer có thể bị hệ điều hành hoãn.
  void sync() {
    final now = DateTime.now();
    state = now;
    _schedule(now);
  }

  void _schedule(DateTime now) {
    _timer?.cancel();
    final wait = nextHomeBoundary(now).difference(now);
    _timer = Timer(wait + const Duration(milliseconds: 500), () => sync());
  }
}

/// Mốc gần nhất làm nội dung Trang chủ đổi: canh giờ mới, nhịp mới hoặc ngày mới.
DateTime nextHomeBoundary(DateTime now) {
  final rhythm = HomeRhythm.nextBoundary(now);
  final midnight = DateTime(now.year, now.month, now.day + 1);
  var branchStart = DateTime(now.year, now.month, now.day, now.hour);
  // Canh giờ bắt đầu ở giờ lẻ (23, 1, 3, ...).
  do {
    branchStart = branchStart.add(const Duration(hours: 1));
  } while (branchStart.hour.isEven);
  assert(HourBranch.at(branchStart) != HourBranch.at(now));
  var next = rhythm;
  if (midnight.isBefore(next)) next = midnight;
  if (branchStart.isBefore(next)) next = branchStart;
  return next;
}

final homeClockProvider = NotifierProvider<HomeClock, DateTime>(HomeClock.new);

/// Nhịp theo giờ hiện tại; chỉ phát khi đổi nhịp.
final homeAutoRhythmProvider = Provider<HomeRhythm>(
  (ref) => HomeRhythm.at(ref.watch(homeClockProvider)),
);

final homeHourBranchProvider = Provider<HourBranch>(
  (ref) => HourBranch.at(ref.watch(homeClockProvider)),
);

/// Ngày hôm nay (đã bỏ giờ); chỉ phát khi qua nửa đêm.
final homeDayProvider = Provider<DateTime>((ref) {
  final now = ref.watch(homeClockProvider);
  return DateTime(now.year, now.month, now.day);
});

/// Nhịp đang hiển thị: theo giờ, trừ khi người dùng chạm nút tròn để xem nhịp
/// khác. Sang nhịp mới theo giờ thì lựa chọn tay bị bỏ.
class HomeRhythmSelection extends Notifier<HomeRhythm> {
  @override
  HomeRhythm build() => ref.watch(homeAutoRhythmProvider);

  void select(HomeRhythm rhythm) => state = rhythm;
}

final homeRhythmProvider = NotifierProvider<HomeRhythmSelection, HomeRhythm>(
  HomeRhythmSelection.new,
);
