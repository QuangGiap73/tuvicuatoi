import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast_request.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_interpretation.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_journal.dart';

import 'kd_cast_flow_fakes.dart';
import 'kd_fixtures.dart';

void main() {
  test('tiêu đề: Bản → Biến khi có hào động, chỉ tên quẻ khi tĩnh', () {
    expect(
      kdReadingTitle(fakeReading('a')),
      'Hỏa Thiên Đại Hữu → Hỏa Trạch Khuê',
    );
    expect(
      kdReadingTitle(fakeReading('a', bian: '', lines: [7, 7, 7, 7, 7, 7])),
      'Hỏa Thiên Đại Hữu',
    );
  });

  test(
    'ngày: ưu tiên chuỗi máy chủ, thiếu thì tự định dạng, không có thì rỗng',
    () {
      expect(kdReadingDateLabel(fakeReading('a')), '14/03 ÂL · 01/05/2026');
      final noDisplay = fakeReading('a', castAtDisplay: '');
      expect(
        kdReadingDateLabel(noDisplay),
        matches(RegExp(r'^\d\d/\d\d/2026 \d\d:\d\d$')),
      );
      final none = fakeReading('a', castAtDisplay: '', withDate: false);
      expect(kdReadingDateLabel(none), '');
    },
  );

  test('hình quẻ: hào động theo giá trị gieo 6/9', () {
    final yaos = kdReadingYaos(fakeReading('a', lines: [7, 8, 9, 6, 7, 8]));
    expect(yaos.map((y) => y.isYang), [true, false, true, false, true, false]);
    expect(yaos.map((y) => y.isMoving), [
      false,
      false,
      true,
      true,
      false,
      false,
    ]);
  });

  test('tìm: câu hỏi, tên quẻ, lĩnh vực; không phân biệt hoa thường', () {
    final items = [
      fakeReading('1', question: 'Mua nhà năm nay được không?'),
      fakeReading(
        '2',
        question: 'Đi du lịch?',
        ben: 'Địa Thiên Thái',
        domain: KdDomain.xuatHanh,
      ),
    ];
    expect(searchKdReadings(items, '').length, 2);
    expect(searchKdReadings(items, 'MUA NHÀ').map((r) => r.id), ['1']);
    expect(searchKdReadings(items, 'thái').map((r) => r.id), ['2']);
    expect(searchKdReadings(items, 'xuất hành').map((r) => r.id), ['2']);
    expect(searchKdReadings(items, 'không có gì'), isEmpty);
  });

  group('dựng lại tham số gieo để luận giải quẻ đã lưu', () {
    KdCast cast(String name) => KdCast.fromBody(kdFixture(name));

    test('3 đồng xu: đủ 6 hào và giờ gieo', () {
      final request = kdRequestFromCast(cast('cast_one_moving'))!;
      expect(request.method, KdMethod.threeCoins);
      expect(request.lines, [7, 7, 9, 7, 8, 7]);
      expect(request.timestamp, isNotNull);
    });

    test('cỏ thi: dùng lại 6 hào', () {
      final request = kdRequestFromCast(cast('cast_yarrow'))!;
      expect(request.method, KdMethod.yarrowStalks);
      expect(request.lines, hasLength(6));
    });

    test('Mai Hoa: chưa đủ dữ liệu gốc nên chỉ xem lại', () {
      expect(kdRequestFromCast(cast('cast_mai_hoa_time')), isNull);
      expect(kdRequestFromCast(cast('cast_mai_hoa_numbers')), isNull);
    });
  });
}
