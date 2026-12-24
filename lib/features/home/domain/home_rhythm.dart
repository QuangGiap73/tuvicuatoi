/// Ba nhịp trong ngày của Trang chủ; mỗi nhịp có nội dung và lối tắt riêng.
enum HomeRhythm {
  morning('NHỊP SÁNG', 5 * 60),
  noon('NHỊP TRƯA', 10 * 60 + 30),
  night('NHỊP TỐI', 18 * 60);

  const HomeRhythm(this.tag, this.startMinute);

  final String tag;

  /// Phút trong ngày bắt đầu nhịp.
  final int startMinute;

  int get endMinute => switch (this) {
    morning => noon.startMinute,
    noon => night.startMinute,
    night => morning.startMinute,
  };

  /// "05:00 – 10:30".
  String get range => '${_hm(startMinute)} – ${_hm(endMinute)}';

  String get heading => '$tag · $range';

  static String _hm(int minute) =>
      '${(minute ~/ 60).toString().padLeft(2, '0')}:'
      '${(minute % 60).toString().padLeft(2, '0')}';

  static HomeRhythm at(DateTime time) {
    final minute = time.hour * 60 + time.minute;
    if (minute >= morning.startMinute && minute < noon.startMinute) {
      return morning;
    }
    if (minute >= noon.startMinute && minute < night.startMinute) return noon;
    return night;
  }

  /// Mốc đổi nhịp gần nhất sau [now].
  static DateTime nextBoundary(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    for (final rhythm in values) {
      final at = today.add(Duration(minutes: rhythm.startMinute));
      if (at.isAfter(now)) return at;
    }
    return DateTime(
      now.year,
      now.month,
      now.day + 1,
      morning.startMinute ~/ 60,
      morning.startMinute % 60,
    );
  }
}
