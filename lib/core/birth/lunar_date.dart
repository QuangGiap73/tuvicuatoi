import 'dart:math' as math;

/// Ngày âm lịch Việt Nam (múi giờ +7), tính theo thuật toán thiên văn của
/// Hồ Ngọc Đức. Dùng để hiện âm lịch của từng ô trên thanh ngày mà không cần
/// gọi server cho mỗi ngày; số liệu chi tiết (can chi, giờ, trực...) vẫn lấy từ API.
class LunarDate {
  const LunarDate({
    required this.day,
    required this.month,
    required this.year,
    required this.isLeapMonth,
  });

  final int day;
  final int month;
  final int year;
  final bool isLeapMonth;

  /// "12/11".
  String get short => '$day/$month';

  /// "Bính Ngọ".
  String get yearCanChi => canChiOfYear(year);

  static const _stems = [
    'Giáp',
    'Ất',
    'Bính',
    'Đinh',
    'Mậu',
    'Kỷ',
    'Canh',
    'Tân',
    'Nhâm',
    'Quý',
  ];
  static const _branches = [
    'Tý',
    'Sửu',
    'Dần',
    'Mão',
    'Thìn',
    'Tỵ',
    'Ngọ',
    'Mùi',
    'Thân',
    'Dậu',
    'Tuất',
    'Hợi',
  ];

  static String canChiOfYear(int year) =>
      '${_stems[(year + 6) % 10]} ${_branches[(year + 8) % 12]}';

  static const _timeZone = 7.0;

  /// Đổi ngày dương lịch [date] sang âm lịch.
  factory LunarDate.fromSolar(DateTime date) =>
      _convert(date.day, date.month, date.year);

  /// Đổi ngày âm lịch sang dương lịch; trả null nếu ngày âm đó không tồn tại
  /// (tháng thiếu chỉ có 29 ngày, năm không nhuận tháng [month], v.v.).
  static DateTime? toSolar({
    required int day,
    required int month,
    required int year,
    bool isLeapMonth = false,
  }) {
    if (day < 1 || day > 30 || month < 1 || month > 12) return null;
    final int a11;
    final int b11;
    if (month < 11) {
      a11 = _lunarMonth11(year - 1);
      b11 = _lunarMonth11(year);
    } else {
      a11 = _lunarMonth11(year);
      b11 = _lunarMonth11(year + 1);
    }
    final k = ((a11 - 2415021.076998695) / 29.530588853 + 0.5).floor();
    var off = month - 11;
    if (off < 0) off += 12;
    if (b11 - a11 > 365) {
      final leapOff = _leapMonthOffset(a11);
      var leapMonth = leapOff - 2;
      if (leapMonth < 0) leapMonth += 12;
      if (isLeapMonth && month != leapMonth) return null;
      if (isLeapMonth || off >= leapOff) off += 1;
    } else if (isLeapMonth) {
      return null;
    }
    final solar = _dateFromJd(_newMoon(k + off) + day - 1);
    // Tháng thiếu không có ngày 30: đổi ngược để chặn ngày bị tràn sang tháng sau.
    final back = _convert(solar.day, solar.month, solar.year);
    final ok =
        back.day == day &&
        back.month == month &&
        back.year == year &&
        back.isLeapMonth == isLeapMonth;
    return ok ? solar : null;
  }

  static DateTime _dateFromJd(int jd) {
    final int b;
    final int c;
    if (jd > 2299160) {
      final a = jd + 32044;
      b = (4 * a + 3) ~/ 146097;
      c = a - (b * 146097) ~/ 4;
    } else {
      b = 0;
      c = jd + 32083;
    }
    final d = (4 * c + 3) ~/ 1461;
    final e = c - (1461 * d) ~/ 4;
    final m = (5 * e + 2) ~/ 153;
    return DateTime(
      b * 100 + d - 4800 + m ~/ 10,
      m + 3 - 12 * (m ~/ 10),
      e - (153 * m + 2) ~/ 5 + 1,
    );
  }

  static int _jdFromDate(int dd, int mm, int yy) {
    final a = (14 - mm) ~/ 12;
    final y = yy + 4800 - a;
    final m = mm + 12 * a - 3;
    return dd +
        (153 * m + 2) ~/ 5 +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045;
  }

  static int _newMoon(int k) {
    final t = k / 1236.85;
    final t2 = t * t;
    final t3 = t2 * t;
    const dr = math.pi / 180;
    var jd1 =
        2415020.75933 + 29.53058868 * k + 0.0001178 * t2 - 0.000000155 * t3;
    jd1 += 0.00033 * math.sin((166.56 + 132.87 * t - 0.009173 * t2) * dr);
    final m = 359.2242 + 29.10535608 * k - 0.0000333 * t2 - 0.00000347 * t3;
    final mpr = 306.0253 + 385.81691806 * k + 0.0107306 * t2 + 0.00001236 * t3;
    final f = 21.2964 + 390.67050646 * k - 0.0016528 * t2 - 0.00000239 * t3;
    var c1 =
        (0.1734 - 0.000393 * t) * math.sin(m * dr) +
        0.0021 * math.sin(2 * dr * m);
    c1 = c1 - 0.4068 * math.sin(mpr * dr) + 0.0161 * math.sin(dr * 2 * mpr);
    c1 = c1 - 0.0004 * math.sin(dr * 3 * mpr);
    c1 = c1 + 0.0104 * math.sin(dr * 2 * f) - 0.0051 * math.sin(dr * (m + mpr));
    c1 =
        c1 -
        0.0074 * math.sin(dr * (m - mpr)) +
        0.0004 * math.sin(dr * (2 * f + m));
    c1 =
        c1 -
        0.0004 * math.sin(dr * (2 * f - m)) -
        0.0006 * math.sin(dr * (2 * f + mpr));
    c1 +=
        0.0010 * math.sin(dr * (2 * f - mpr)) +
        0.0005 * math.sin(dr * (2 * mpr + m));
    final deltaT = t < -11
        ? 0.001 +
              0.000839 * t +
              0.0002261 * t2 -
              0.00000845 * t3 -
              0.000000081 * t * t3
        : -0.000278 + 0.000265 * t + 0.000262 * t2;
    return (jd1 + c1 - deltaT + 0.5 + _timeZone / 24).floor();
  }

  static int _sunLongitude(int jdn) {
    final t = (jdn - 2451545.5 - _timeZone / 24) / 36525;
    final t2 = t * t;
    const dr = math.pi / 180;
    final m =
        357.52910 + 35999.05030 * t - 0.0001559 * t2 - 0.00000048 * t * t2;
    final l0 = 280.46645 + 36000.76983 * t + 0.0003032 * t2;
    var dl = (1.914600 - 0.004817 * t - 0.000014 * t2) * math.sin(dr * m);
    dl +=
        (0.019993 - 0.000101 * t) * math.sin(dr * 2 * m) +
        0.000290 * math.sin(dr * 3 * m);
    var l = (l0 + dl) * dr;
    l -= math.pi * 2 * (l / (math.pi * 2)).floor();
    return (l / math.pi * 6).floor();
  }

  static int _lunarMonth11(int yy) {
    final off = _jdFromDate(31, 12, yy) - 2415021;
    final k = (off / 29.530588853).floor();
    var nm = _newMoon(k);
    if (_sunLongitude(nm) >= 9) nm = _newMoon(k - 1);
    return nm;
  }

  static int _leapMonthOffset(int a11) {
    final k = ((a11 - 2415021.076998695) / 29.530588853 + 0.5).floor();
    var last = 0;
    var i = 1;
    var arc = _sunLongitude(_newMoon(k + i));
    do {
      last = arc;
      i++;
      arc = _sunLongitude(_newMoon(k + i));
    } while (arc != last && i < 14);
    return i - 1;
  }

  static LunarDate _convert(int dd, int mm, int yy) {
    final dayNumber = _jdFromDate(dd, mm, yy);
    final k = ((dayNumber - 2415021.076998695) / 29.530588853).floor();
    var monthStart = _newMoon(k + 1);
    if (monthStart > dayNumber) monthStart = _newMoon(k);
    var a11 = _lunarMonth11(yy);
    var b11 = a11;
    int lunarYear;
    if (a11 >= monthStart) {
      lunarYear = yy;
      a11 = _lunarMonth11(yy - 1);
    } else {
      lunarYear = yy + 1;
      b11 = _lunarMonth11(yy + 1);
    }
    final lunarDay = dayNumber - monthStart + 1;
    final diff = ((monthStart - a11) / 29).floor();
    var leap = false;
    var lunarMonth = diff + 11;
    if (b11 - a11 > 365) {
      final leapDiff = _leapMonthOffset(a11);
      if (diff >= leapDiff) {
        lunarMonth = diff + 10;
        if (diff == leapDiff) leap = true;
      }
    }
    if (lunarMonth > 12) lunarMonth -= 12;
    if (lunarMonth >= 11 && diff < 4) lunarYear -= 1;
    return LunarDate(
      day: lunarDay,
      month: lunarMonth,
      year: lunarYear,
      isLeapMonth: leap,
    );
  }
}
