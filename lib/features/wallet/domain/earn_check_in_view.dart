import 'wallet_models.dart';

/// Một ô của lưới Điểm Danh 7 ngày: ngày, thưởng và trạng thái đã tính sẵn.
typedef EarnCheckInCell = ({CheckInDay day, CheckInDayStatus status});

/// Khối Điểm Danh trong màn Kiếm Xu, tính thuần từ [EarnCoinsInfo] để widget
/// chỉ việc vẽ và so sánh theo giá trị (không dựng lại khi dữ liệu không đổi).
class EarnCheckInView {
  const EarnCheckInView({
    required this.cells,
    required this.streak,
    required this.hasCheckedInToday,
    required this.claimableReward,
    required this.bonusReward,
  });

  /// Tối đa 7 ngày đầu của chu kỳ.
  final List<EarnCheckInCell> cells;

  /// Số ngày đã điểm danh liên tiếp (giới hạn trong chu kỳ).
  final int streak;
  final bool hasCheckedInToday;

  /// Xu nhận được nếu điểm danh ngay; `null` khi hôm nay đã điểm danh.
  final int? claimableReward;

  /// Phần thưởng của ngày cuối chu kỳ ("đủ 7 ngày nhận +50 Xu").
  final int bonusReward;

  int get dayCount => cells.length;

  static EarnCheckInView? of(EarnCoinsInfo info) {
    final days = info.checkInDays.take(7).toList(growable: false);
    if (days.isEmpty) return null;
    final claimable = info.claimableCheckInDay;
    int? reward;
    if (claimable != null) {
      for (final day in days) {
        if (day.day == claimable) reward = day.rewardCoins;
      }
    }
    return EarnCheckInView(
      cells: [for (final day in days) (day: day, status: info.statusFor(day))],
      streak: info.streakDays.clamp(0, days.length).toInt(),
      hasCheckedInToday: info.hasCheckedInToday,
      claimableReward: reward,
      bonusReward: days.last.rewardCoins,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is EarnCheckInView &&
      other.streak == streak &&
      other.hasCheckedInToday == hasCheckedInToday &&
      other.claimableReward == claimableReward &&
      other.bonusReward == bonusReward &&
      other.cells.length == cells.length &&
      [
        for (var i = 0; i < cells.length; i++)
          cells[i].day.day == other.cells[i].day.day &&
              cells[i].day.rewardCoins == other.cells[i].day.rewardCoins &&
              cells[i].status == other.cells[i].status,
      ].every((same) => same);

  @override
  int get hashCode => Object.hash(
    streak,
    hasCheckedInToday,
    claimableReward,
    bonusReward,
    Object.hashAll([for (final c in cells) (c.day.day, c.status)]),
  );
}
