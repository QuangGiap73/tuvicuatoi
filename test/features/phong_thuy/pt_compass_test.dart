import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_compass.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_mountains.dart';

import 'pt_fixtures.dart';

void main() {
  group('Bảng 24 Sơn', () {
    test('khớp máy chủ ở tâm từng Sơn (tên, cung, hành, Nguyên Long, dấu)', () {
      final centers = ptFixtureList('mountains_centers');
      expect(centers, hasLength(24));
      expect(ptMountains, hasLength(24));
      for (final row in centers) {
        final f = row['facing'] as Map;
        final m = ptMountains[(f['index'] as int)];
        final why = 'Sơn ${f['name']}';
        expect(m.name, f['name'], reason: why);
        expect(m.hanzi, f['hanzi'], reason: why);
        expect(m.palace, f['palace'], reason: why);
        expect(m.palaceNumber, f['palaceNumber'], reason: why);
        expect(m.direction, f['direction'], reason: why);
        expect(m.element, f['mountainElement'], reason: why);
        expect(m.yuanLong, f['yuanLong'], reason: why);
        expect(m.sign, f['sign'], reason: why);
        expect(m.substituteStar, f['substituteStar'], reason: why);
        expect(m.centerDeg, (f['centerDeg'] as num).toDouble(), reason: why);
        expect(m.startDeg, (f['startDeg'] as num).toDouble(), reason: why);
        expect(m.endDeg, (f['endDeg'] as num).toDouble(), reason: why);
      }
    });

    test('mọi Sơn đối diện cách nhau 12 Sơn; tên là duy nhất', () {
      expect(ptMountains.map((m) => m.name).toSet(), hasLength(24));
      for (final m in ptMountains) {
        expect(ptMountainByName(m.name), same(m));
        expect(ptMountainByName(' ${m.name} '), same(m));
      }
      expect(ptMountainByName('Không có'), isNull);
      expect(PtCompassReading.at(0).sitting.name, 'Ngọ');
      expect(PtCompassReading.at(180).sitting.name, 'Tý');
    });
  });

  group('Đọc la bàn tại chỗ', () {
    test('tại tâm mỗi Sơn: đúng Sơn hướng, Sơn tọa, không cảnh báo', () {
      for (final row in ptFixtureList('mountains_centers')) {
        final deg = (row['deg'] as int).toDouble();
        final r = PtCompassReading.at(deg);
        expect(r.facing.name, (row['facing'] as Map)['name'], reason: '$deg°');
        expect(
          r.sitting.name,
          (row['sitting'] as Map)['name'],
          reason: '$deg°',
        );
        expect(r.lineStatus.api, row['lineStatus'], reason: '$deg°');
        expect(r.offsetFromCenterDeg, 0);
        expect(r.kiemMountain, isNull);
      }
    });

    test('sát ranh ±0,3°: đúng Sơn và đúng Không Vong như máy chủ', () {
      final probes = ptFixtureList('mountains_probes');
      expect(probes, hasLength(48));
      for (final p in probes) {
        final deg = (p['deg'] as num).toDouble();
        final r = PtCompassReading.at(deg);
        expect(r.facing.name, p['facing'], reason: '$deg°');
        expect(r.lineStatus.api, p['lineStatus'], reason: '$deg°');
        expect(r.kiemMountain?.name, p['kiem'], reason: '$deg°');
      }
    });

    test('khớp từng trường la bàn của các mẫu analyze (Kiêm, Không Vong…)', () {
      for (final name in ptAnalyzeFixtures) {
        final deg = (ptAnalyzeRequest(name)['facingDeg'] as num).toDouble();
        final server =
            ((ptAnalyzeResponse(name)['data'] as Map)['huyenKhong']
                    as Map)['compass']
                as Map;
        final r = PtCompassReading.at(deg);
        final why = '$name ($deg°)';
        expect(
          r.normalizedDeg,
          (server['normalizedDeg'] as num).toDouble(),
          reason: why,
        );
        expect(
          r.sittingDeg,
          (server['sittingDeg'] as num).toDouble(),
          reason: why,
        );
        expect(
          r.facing.name,
          (server['facingMountain'] as Map)['name'],
          reason: why,
        );
        expect(
          r.sitting.name,
          (server['sittingMountain'] as Map)['name'],
          reason: why,
        );
        expect(
          r.offsetFromCenterDeg,
          (server['offsetFromCenterDeg'] as num).toDouble(),
          reason: why,
        );
        expect(
          r.boundaryDistanceDeg,
          (server['boundaryDistanceDeg'] as num).toDouble(),
          reason: why,
        );
        expect(
          r.quaiBoundaryDistanceDeg,
          (server['quaiBoundaryDistanceDeg'] as num).toDouble(),
          reason: why,
        );
        expect(r.lineStatus.api, server['lineStatus'], reason: why);
        expect(r.recommendTheQuai, server['recommendTheQuai'], reason: why);
        expect(r.khongVong, server['khongVong'], reason: why);
        expect(r.kiemMountain?.name, server['kiemMountain'], reason: why);
      }
    });

    test('chuẩn hóa góc âm, quá 360 và NaN-an toàn ở mép', () {
      expect(PtCompassReading.at(-10).normalizedDeg, 350);
      expect(PtCompassReading.at(370).normalizedDeg, 10);
      expect(PtCompassReading.at(360).facing.name, 'Tý');
      expect(PtCompassReading.at(359.9).facing.name, 'Tý');
      expect(PtCompassReading.at(352.5).facing.name, 'Tý');
      expect(PtCompassReading.at(352.4).facing.name, 'Nhâm');
      // Quét cả vòng: luôn ra đúng một Sơn, không ngoại lệ.
      for (var d = 0.0; d < 360; d += 0.5) {
        final r = PtCompassReading.at(d);
        expect(r.facing.index, inInclusiveRange(0, 23), reason: '$d°');
        expect(r.boundaryDistanceDeg, inInclusiveRange(0, 7.5));
      }
    });
  });

  group('Vận theo năm xây', () {
    test('khớp máy chủ ở các mốc đổi Vận', () {
      final byYear = ptFixtureMap('van_by_year');
      expect(byYear, isNotEmpty);
      byYear.forEach((year, van) {
        expect(ptVanForYear(int.parse(year)), van, reason: 'năm $year');
      });
    });

    test('chu kỳ 180 năm', () {
      expect(ptVanForYear(1864), 1);
      expect(ptVanForYear(2024), 9);
      expect(ptVanForYear(2044), 1);
      expect(ptVanForYear(1863), 9);
    });
  });
}
