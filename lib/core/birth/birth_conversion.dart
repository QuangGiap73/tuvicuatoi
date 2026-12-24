import 'birth_profile.dart';
import 'lunar_date.dart';

/// Ngày sinh ở cả hai lịch: [solar] để lập lá số, [lunar] để hiển thị.
final class BirthConversion {
  const BirthConversion({required this.solar, required this.lunar});

  final BirthDate solar;
  final LunarDate lunar;

  /// Quy đổi [date] nhập theo [calendar]. Trả null nếu ngày không tồn tại
  /// (ví dụ 30/2 dương lịch, hoặc tháng nhuận không có trong năm âm đó).
  static BirthConversion? of(
    BirthDate date,
    BirthCalendar calendar, {
    bool isLeap = false,
  }) {
    if (calendar == BirthCalendar.solar) {
      if (date.day > BirthDate.maxDay(calendar, date.month, date.year)) {
        return null;
      }
      return BirthConversion(
        solar: date,
        lunar: LunarDate.fromSolar(DateTime(date.year, date.month, date.day)),
      );
    }
    final solar = LunarDate.toSolar(
      day: date.day,
      month: date.month,
      year: date.year,
      isLeapMonth: isLeap,
    );
    if (solar == null) return null;
    return BirthConversion(
      solar: BirthDate(day: solar.day, month: solar.month, year: solar.year),
      lunar: LunarDate(
        day: date.day,
        month: date.month,
        year: date.year,
        isLeapMonth: isLeap,
      ),
    );
  }

  /// Ngày sinh âm lịch dạng [BirthDate] (năm là năm âm lịch).
  BirthDate get lunarDate =>
      BirthDate(day: lunar.day, month: lunar.month, year: lunar.year);

  /// "08/07 Giáp Thân" hoặc "01/06 nhuận Ất Tỵ".
  String get lunarLabel =>
      '${_two(lunar.day)}/${_two(lunar.month)}'
      '${lunar.isLeapMonth ? ' nhuận' : ''} ${lunar.yearCanChi}';

  static String _two(int value) => value.toString().padLeft(2, '0');
}
