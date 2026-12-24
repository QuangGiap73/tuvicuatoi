import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/daily_fortune.dart';
import '../../domain/daily_view.dart';
import '../../domain/personal_fortune.dart';
import 'daily_fortune_controller.dart';

/// Tab đang xem (Vận Cá Nhân / Lịch Vạn Niên). Chỉ là trạng thái giao diện
/// nên tách khỏi controller dữ liệu.
class DailyTabController extends Notifier<DailyTab> {
  @override
  DailyTab build() => DailyTab.personal;

  void select(DailyTab tab) => state = tab;
}

final dailyTabProvider = NotifierProvider<DailyTabController, DailyTab>(
  DailyTabController.new,
);

/// Lưới giờ: chỉ giờ Hoàng Đạo (mặc định) hoặc đủ 12 canh giờ.
class DailyShowAllHours extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final dailyShowAllHoursProvider = NotifierProvider<DailyShowAllHours, bool>(
  DailyShowAllHours.new,
);

final dailySelectedDateProvider = Provider.autoDispose<DateTime>(
  (ref) =>
      ref.watch(dailyFortuneControllerProvider.select((s) => s.selectedDate)),
);

final dailyFortuneDataProvider = Provider.autoDispose<DailyFortune?>(
  (ref) => ref.watch(dailyFortuneControllerProvider.select((s) => s.fortune)),
);

final dailyPersonalProvider = Provider.autoDispose<PersonalFortune?>(
  (ref) => ref.watch(
    dailyFortuneControllerProvider.select((s) => s.fortune?.personal),
  ),
);
