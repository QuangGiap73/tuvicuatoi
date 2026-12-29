import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_board_views.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast_facts.dart';

import 'kd_fixtures.dart';

KdCast _cast(String name) => KdCast.fromBody(kdFixture(name));

void main() {
  group('KdCastFacts (khối "Chi tiết lập quẻ")', () {
    test('dựng đủ giờ, Tứ Trụ, tiết khí, nhật thần, nguyệt lệnh', () {
      final f = KdCastFacts.of(_cast('cast_one_moving'));
      expect(f.method, '3 Đồng Xu');
      expect(f.shortTime, '09:30 01/03');
      expect(f.solarTime, '09:30 · 01/03/2026 (UTC+7)');
      expect(f.lunarTime, 'Giờ Tỵ · ngày 13/1/2026 (năm Bính Ngọ)');
      expect(f.pillars, [
        ('Giờ', 'Kỷ Tỵ'),
        ('Ngày', 'Giáp Tuất'),
        ('Tháng', 'Canh Dần'),
        ('Năm', 'Bính Ngọ'),
      ]);
      expect(f.solarTerm, 'Vũ Thủy');
      expect(f.nhatThan, 'Tuất (Thổ)');
      expect(f.nguyetLenh, 'Dần (Mộc)');
      expect(f.tuanKhong, ['Thân', 'Dậu']);
      expect(f.nguyetPha, 'Thân');
      expect(f.nhatXung, 'Thìn');
      expect(f.hasDetails, isTrue);
    });

    test('giờ hiển thị theo giờ Việt Nam dù múi giờ của máy là gì', () {
      // 09:30 +07:00 = 02:30 UTC; kết quả vẫn phải là 09:30.
      expect(
        KdCastFacts.of(_cast('cast_static')).solarTime,
        contains('(UTC+7)'),
      );
      expect(
        KdCastFacts.of(_cast('cast_one_moving')).solarTime,
        startsWith('09:30'),
      );
    });

    test('mọi quẻ mẫu đều dựng được, không ném lỗi', () {
      for (final n in [
        'cast_one_moving',
        'cast_all_moving',
        'cast_static',
        'cast_yarrow',
        'cast_mai_hoa_time',
        'cast_mai_hoa_numbers',
      ]) {
        final f = KdCastFacts.of(_cast(n));
        expect(f.method, isNotEmpty, reason: n);
      }
    });
  });

  group('bảng quẻ biến và quẻ hỗ', () {
    test(
      'quẻ biến: 6 hào, Lục Thân theo cung quẻ chủ, Thế/Ứng theo quẻ biến',
      () {
        final cast = _cast('cast_one_moving');
        final lines = kdBianLines(cast);
        expect(lines.map((l) => l.position), [1, 2, 3, 4, 5, 6]);
        expect(lines.map((l) => l.ben.lucThan), [
          'Quan Quỷ',
          'Thê Tài',
          'Phụ Mẫu',
          'Huynh Đệ',
          'Phụ Mẫu',
          'Quan Quỷ',
        ]);
        // Hào biến không còn là "động" và không có Phục Thần.
        expect(lines.every((l) => !l.isMoving && l.phucThan == null), isTrue);
        expect(lines.firstWhere((l) => l.position == 4).roleMarker, 'Thế');
        expect(lines.firstWhere((l) => l.position == 1).roleMarker, 'Ứng');
        // Lục Thú dùng chung với quẻ chủ.
        expect(
          lines.map((l) => l.lucThu),
          cast.boardLines.map((l) => l.lucThu),
        );
      },
    );

    test('quẻ tĩnh: không có bảng quẻ biến', () {
      expect(kdBianLines(_cast('cast_static')), isEmpty);
      expect(kdBianTags(_cast('cast_static')), isEmpty);
    });

    test('nhãn quan hệ chỉ ở hào động, đúng vị trí', () {
      expect(kdBianTags(_cast('cast_one_moving')), {3: 'Hóa Thoái Thần'});
    });

    test(
      'quẻ hỗ: Lục Thân theo cung của chính nó, Phục Thần và Lục Thú đủ',
      () {
        final cast = _cast('cast_one_moving');
        final lines = kdHoLines(cast);
        expect(lines, hasLength(6));
        expect(lines.firstWhere((l) => l.position == 2).roleMarker, 'Ứng');
        expect(lines.firstWhere((l) => l.position == 5).roleMarker, 'Thế');
        expect(
          lines.map((l) => l.lucThu),
          cast.boardLines.map((l) => l.lucThu),
        );
        expect(lines.any((l) => l.monthStrength.isNotEmpty), isTrue);
      },
    );

    test('máy chủ thiếu bảng hỗ / biến thì trả rỗng, không ném lỗi', () {
      final raw = kdFixture('cast_one_moving');
      final data = Map<String, dynamic>.from(raw['data'] as Map);
      final board = Map<String, dynamic>.from(data['lucHaoBoard'] as Map)
        ..remove('hoBoard')
        ..remove('bianBoard');
      data['lucHaoBoard'] = board;
      final cast = KdCast.fromBody({'success': true, 'data': data});
      expect(kdHoLines(cast), isEmpty);
      // Vẫn có bảng biến vì dữ liệu nằm trong từng hào; chỉ thiếu Thế/Ứng.
      expect(kdBianLines(cast), hasLength(6));
      expect(kdBianLines(cast).every((l) => l.roleMarker == null), isTrue);
    });
  });
}
