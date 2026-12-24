import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/birth/birth_profile.dart';

void main() {
  group('BirthSummary.fromYear', () {
    test('2004 nam là Giáp Thân, Tuyền Trung Thủy, cung Khôn Thổ', () {
      final summary = BirthSummary.fromYear(2004, BirthGender.male);
      expect(summary.canChi, 'Giáp Thân');
      expect(summary.napAm, 'Tuyền Trung Thủy');
      expect(summary.polarity, 'Dương Nam');
      expect(summary.palaceName, 'Khôn');
      expect(summary.palaceElement, 'Thổ');
    });

    test('1990 nữ là Canh Ngọ, Lộ Bàng Thổ, cung Cấn', () {
      final summary = BirthSummary.fromYear(1990, BirthGender.female);
      expect(summary.canChi, 'Canh Ngọ');
      expect(summary.napAm, 'Lộ Bàng Thổ');
      expect(summary.polarity, 'Dương Nữ');
      expect(summary.palaceName, 'Cấn');
    });

    test('1985 nam là Ất Sửu, Hải Trung Kim, cung Càn', () {
      final summary = BirthSummary.fromYear(1985, BirthGender.male);
      expect(summary.canChi, 'Ất Sửu');
      expect(summary.napAm, 'Hải Trung Kim');
      expect(summary.polarity, 'Âm Nam');
      expect(summary.palaceName, 'Càn');
    });

    test('chu kỳ 60 năm lặp lại và năm Giáp Tý là Hải Trung Kim', () {
      expect(BirthSummary.fromYear(1984, BirthGender.male).canChi, 'Giáp Tý');
      expect(
        BirthSummary.fromYear(1984, BirthGender.male).napAm,
        'Hải Trung Kim',
      );
      expect(BirthSummary.fromYear(2044, BirthGender.male).canChi, 'Giáp Tý');
    });

    test('mọi năm 1900–2030, cả hai giới đều cho cung hợp lệ', () {
      const valid = {'Khảm', 'Khôn', 'Chấn', 'Tốn', 'Càn', 'Đoài', 'Cấn', 'Ly'};
      for (var year = 1900; year <= 2030; year++) {
        for (final gender in BirthGender.values) {
          final summary = BirthSummary.fromYear(year, gender);
          expect(valid, contains(summary.palaceName), reason: '$year $gender');
        }
      }
    });
  });

  group('BirthDate.maxDay', () {
    test('Dương lịch tính đúng tháng 2 nhuận và không nhuận', () {
      expect(BirthDate.maxDay(BirthCalendar.solar, 2, 2000), 29);
      expect(BirthDate.maxDay(BirthCalendar.solar, 2, 1900), 28);
      expect(BirthDate.maxDay(BirthCalendar.solar, 2, 2004), 29);
      expect(BirthDate.maxDay(BirthCalendar.solar, 2, 2001), 28);
    });

    test('Dương lịch phân biệt tháng 30 và 31 ngày', () {
      expect(BirthDate.maxDay(BirthCalendar.solar, 4, 2001), 30);
      expect(BirthDate.maxDay(BirthCalendar.solar, 12, 2001), 31);
    });

    test('Âm lịch luôn cho tối đa 30 ngày', () {
      expect(BirthDate.maxDay(BirthCalendar.lunar, 2, 2001), 30);
    });
  });

  test('BirthDate định dạng ngày / tháng / năm có số 0 đầu', () {
    expect(
      const BirthDate(day: 5, month: 8, year: 2004).toString(),
      '05 / 08 / 2004',
    );
  });

  test('canh giờ Tý gộp 23:00–00:59', () {
    expect(BirthHour.ty.label, 'Giờ Tý (23:00 – 00:59)');
    expect(BirthHour.values, hasLength(12));
  });
}
