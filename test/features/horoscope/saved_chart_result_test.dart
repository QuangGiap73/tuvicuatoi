import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/horoscope/domain/chart_result.dart';

void main() {
  test('parses Django saved chart info and palace star objects', () {
    final result = ChartResult.fromJson({
      'info': {
        'full_name': 'Nguyễn Văn Giáp',
        'solar_date': '15/08/1992',
        'hour_chi_name': 'Thìn',
        'ban_menh': 'Kiếm Phong Kim',
        'cuc_name': 'Kim Tứ Cục',
        'chu_menh': 'Vũ Khúc',
      },
      'palaces': [
        {
          'name': 'MỆNH',
          'branch': 'Tỵ',
          'can_chi': 'Giáp Tý',
          'majorStars': [
            {'name': 'Tử Vi', 'type': 'CHINH'},
          ],
          'minorStars': [
            {'name': 'Thiên Khôi', 'type': 'CAT'},
          ],
          'badStars': [
            {'name': 'Kình Dương', 'type': 'SAT'},
          ],
          'decadeAge': 4,
        },
      ],
    });

    expect(result.fullName, 'Nguyễn Văn Giáp');
    expect(result.solarDate, '15/08/1992');
    expect(result.hourBranch, 'Thìn');
    expect(result.menh, 'Kiếm Phong Kim');
    expect(result.cuc, 'Kim Tứ Cục');
    expect(result.chuMenh, 'Vũ Khúc');
    expect(result.palaces, hasLength(1));
    expect(result.palaces.single.id, 'Tỵ');
    expect(result.palaces.single.canChi, 'Giáp Tý');
    expect(result.palaces.single.mainStars.single.name, 'Tử Vi');
    expect(result.palaces.single.luckyStars, ['Thiên Khôi']);
    expect(result.palaces.single.badStars, ['Kình Dương']);
    expect(result.palaces.single.daiHanAge, 4);
  });
}
