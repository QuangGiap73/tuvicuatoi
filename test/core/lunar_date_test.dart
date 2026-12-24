import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/birth/lunar_date.dart';

void main() {
  // Mốc đối chiếu lấy từ API https://tuvicuatoi.com/api/tuvi/daily-fortune.
  final cases = <(DateTime, int, int, int, bool)>[
    (DateTime(2026, 12, 21), 13, 11, 2026, false),
    (DateTime(2026, 2, 17), 1, 1, 2026, false),
    (DateTime(2026, 2, 16), 29, 12, 2025, false),
    (DateTime(2025, 7, 25), 1, 6, 2025, true),
    (DateTime(2025, 7, 24), 30, 6, 2025, false),
    (DateTime(2025, 8, 23), 1, 7, 2025, false),
    (DateTime(2024, 2, 10), 1, 1, 2024, false),
    (DateTime(2023, 3, 22), 1, 2, 2023, true),
    (DateTime(2023, 4, 20), 1, 3, 2023, false),
    (DateTime(2026, 6, 1), 16, 4, 2026, false),
    (DateTime(2027, 1, 10), 3, 12, 2026, false),
    (DateTime(2026, 11, 9), 1, 10, 2026, false),
  ];

  for (final (date, day, month, year, leap) in cases) {
    test('${date.toIso8601String().substring(0, 10)} → $day/$month/$year', () {
      final lunar = LunarDate.fromSolar(date);
      expect(
        (lunar.day, lunar.month, lunar.year, lunar.isLeapMonth),
        (day, month, year, leap),
      );
    });
  }

  for (final (date, day, month, year, leap) in cases) {
    test('âm $day/$month/$year${leap ? ' nhuận' : ''} → dương', () {
      final solar = LunarDate.toSolar(
        day: day,
        month: month,
        year: year,
        isLeapMonth: leap,
      );
      expect(solar, DateTime(date.year, date.month, date.day));
    });
  }

  test('Âm lịch không tồn tại thì trả null', () {
    // 2026 không nhuận tháng 6; 2025 nhuận tháng 6.
    expect(
      LunarDate.toSolar(day: 1, month: 6, year: 2026, isLeapMonth: true),
      isNull,
    );
    expect(
      LunarDate.toSolar(day: 1, month: 6, year: 2025, isLeapMonth: true),
      DateTime(2025, 7, 25),
    );
    expect(LunarDate.toSolar(day: 31, month: 1, year: 2026), isNull);
    expect(LunarDate.toSolar(day: 0, month: 1, year: 2026), isNull);
    expect(LunarDate.toSolar(day: 1, month: 13, year: 2026), isNull);
  });

  test('dương → âm → dương khớp trong ba thập kỷ', () {
    for (
      var d = DateTime(2000, 1, 1);
      d.year < 2030;
      d = d.add(const Duration(days: 9))
    ) {
      final l = LunarDate.fromSolar(d);
      final back = LunarDate.toSolar(
        day: l.day,
        month: l.month,
        year: l.year,
        isLeapMonth: l.isLeapMonth,
      );
      expect(back, DateTime(d.year, d.month, d.day), reason: '$d');
    }
  });

  test('can chi năm', () {
    expect(LunarDate.canChiOfYear(2026), 'Bính Ngọ');
    expect(LunarDate.canChiOfYear(1984), 'Giáp Tý');
  });
}
