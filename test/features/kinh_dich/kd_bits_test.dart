import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_bits.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_hexagram_index.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_trigram.dart';

import 'kd_fixtures.dart';

void main() {
  final library = kdLibrary();

  group('KdBits', () {
    test('6 hào gieo → bit: 7 và 9 là dương, 6 và 8 là âm', () {
      expect(KdBits.fromLines([7, 8, 9, 6, 7, 8]), '101010');
    });

    test('hào động: chỉ 6 và 9', () {
      expect(KdBits.movingOf([7, 8, 9, 6, 7, 8]), [3, 4]);
      expect(KdBits.movingOf([7, 7, 7, 8, 8, 8]), isEmpty);
    });

    test('biến, hỗ, thác, tông trên quẻ đơn giản', () {
      expect(KdBits.changed('111111', [1, 6]), '011110');
      expect(KdBits.thac('110100'), '001011');
      expect(KdBits.tong('110100'), '001011');
      expect(KdBits.tong('111000'), '000111');
      // Hỗ: hạ = hào 2-3-4, thượng = hào 3-4-5.
      expect(KdBits.ho('101100'), '011110');
    });

    test('toLines là nghịch đảo của fromLines + movingOf', () {
      for (final bits in ['000000', '111111', '101001', '010110']) {
        for (final moving in [
          <int>[],
          [1],
          [3, 4],
          [1, 2, 3, 4, 5, 6],
        ]) {
          final lines = KdBits.toLines(bits, moving);
          expect(KdBits.fromLines(lines), bits);
          expect(KdBits.movingOf(lines), moving);
          expect(lines.every((v) => v >= 6 && v <= 9), isTrue);
        }
      }
    });

    test('isValid chỉ nhận đúng 6 ký tự 0/1', () {
      expect(KdBits.isValid('101010'), isTrue);
      expect(KdBits.isValid('10101'), isFalse);
      expect(KdBits.isValid('10101x'), isFalse);
    });
  });

  group('Bát Quái', () {
    test('8 quái, số thứ tự 1..8, bit không trùng nhau', () {
      expect(KdTrigram.all, hasLength(8));
      expect({for (final t in KdTrigram.all) t.bits}, hasLength(8));
      expect(KdTrigram.byId(3)?.name, 'Ly');
      expect(KdTrigram.byId(9), isNull);
      expect(KdTrigram.byBits('101')?.name, 'Ly');
    });

    test('đúng cả 64 quẻ của máy chủ: bit khớp thượng quái / hạ quái', () {
      expect(library.isComplete, isTrue);
      for (final h in library.all) {
        expect(h.hasValidBits, isTrue, reason: 'quẻ ${h.id}');
        expect(
          KdTrigram.byBits(KdBits.lower(h.bits))?.id,
          h.lowerTrigram,
          reason: 'hạ quái quẻ ${h.id}',
        );
        expect(
          KdTrigram.byBits(KdBits.upper(h.bits))?.id,
          h.upperTrigram,
          reason: 'thượng quái quẻ ${h.id}',
        );
      }
    });
  });

  group('Thư viện 64 quẻ', () {
    test('nameLines: hai quái một dòng, tên riêng một dòng, đủ 64 quẻ', () {
      expect(library.byId(14)?.nameLines, ['Hỏa Thiên', 'Đại Hữu']);
      for (final h in library.all) {
        final lines = h.nameLines;
        expect(lines.join(' '), h.hanVietName, reason: 'quẻ ${h.id}');
        expect(lines.length, lessThanOrEqualTo(2), reason: 'quẻ ${h.id}');
        expect(lines.every((l) => l.isNotEmpty), isTrue);
      }
    });

    test('tra theo số, theo bit và ma trận 8×8 đủ 64 ô khác nhau', () {
      expect(library.byId(14)?.hanVietName, 'Hỏa Thiên Đại Hữu');
      expect(library.byBits('111101')?.id, 14);
      final seen = <int>{};
      for (var u = 1; u <= 8; u++) {
        for (var l = 1; l <= 8; l++) {
          final h = library.at(u, l);
          expect(h, isNotNull, reason: 'ô $u×$l');
          seen.add(h!.id);
        }
      }
      expect(seen, hasLength(64));
    });

    test('mỗi cung (Bát Cung) có đúng 8 quẻ', () {
      expect(kdPalaceNames, hasLength(8));
      for (final name in kdPalaceNames) {
        expect(library.inPalace(name), hasLength(8), reason: name);
      }
    });

    test('tìm không phân biệt dấu, hoa thường; theo số và theo tên', () {
      expect(library.search(''), hasLength(64));
      expect(library.search('14').map((h) => h.id), [14]);
      expect(library.search('#14').map((h) => h.id), [14]);
      expect(library.search('65'), isEmpty);
      expect(library.search('khiem').map((h) => h.id), contains(15));
      expect(library.search('KHIÊM').map((h) => h.id), contains(15));
      expect(library.search('dai huu').map((h) => h.id), contains(14));
      expect(library.search('zzzz'), isEmpty);
    });
  });

  group('suy quẻ trên máy khớp máy chủ', () {
    for (final name in kdCastFixtures) {
      test(name, () {
        final cast = KdCast.fromBody(kdFixture(name));
        final bits = KdBits.fromLines(cast.lines);
        final ben = library.byBits(bits);
        expect(ben?.id, cast.ben.id, reason: 'bản quái');
        expect(bits, cast.ben.bits);
        expect(KdBits.movingOf(cast.lines), cast.movingLines);
        expect(
          library.changed(ben!, cast.movingLines)?.id,
          cast.bian.id,
          reason: 'biến quái',
        );
        expect(library.ho(ben)?.id, cast.ho.id, reason: 'hỗ quái');
        expect(library.thac(ben)?.id, cast.thac.id, reason: 'thác quái');
        expect(library.tong(ben)?.id, cast.tong.id, reason: 'tông quái');
      });
    }
  });
}
