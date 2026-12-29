import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast_request.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_hexagram_detail.dart';

import 'kd_fixtures.dart';

void main() {
  group('KdCast đọc mẫu thật của máy chủ', () {
    test('1 hào động: quẻ 14 → 38, hào 3, Thế/Ứng đúng chỗ', () {
      final c = KdCast.fromBody(kdFixture('cast_one_moving'));
      expect(c.method, KdMethod.threeCoins);
      expect(c.lines, [7, 7, 9, 7, 8, 7]);
      expect(c.movingLines, [3]);
      expect(c.hasMoving, isTrue);
      expect(c.isStatic, isFalse);
      expect(
        [c.ben.id, c.bian.id, c.ho.id, c.thac.id, c.tong.id],
        [14, 38, 43, 8, 13],
      );
      expect(c.benPalace?.name, 'Càn');
      expect(c.benPalace?.position, 'Quy hồn');
      expect(c.boardLines, hasLength(6));
      expect(c.boardLines.map((l) => l.roleMarker), [
        null,
        null,
        'Thế',
        null,
        null,
        'Ứng',
      ]);
      expect(c.boardLines[2].isMoving, isTrue);
      expect(c.boardLines[2].bian?.chi, 'Sửu');
      expect(c.hoBoard?.lines, hasLength(6));
      expect(c.bianBoard?.lines, hasLength(6));
      expect(c.formattedTable, isNotEmpty);
    });

    test('lịch: ngày giờ gieo, âm lịch, tứ trụ, tuần không', () {
      final cal = KdCast.fromBody(kdFixture('cast_one_moving')).calendar;
      expect(cal.timestamp, DateTime.parse('2026-03-01T09:30:00+07:00'));
      expect([cal.lunarYear, cal.lunarMonth, cal.lunarDay], [2026, 1, 13]);
      expect(cal.isLeapMonth, isFalse);
      expect(cal.year?.label, 'Bính Ngọ');
      expect(cal.month?.label, 'Canh Dần');
      expect(cal.day?.label, 'Giáp Tuất');
      expect(cal.fourPillars.split(' / '), hasLength(4));
      expect(cal.tuanKhong, ['Thân', 'Dậu']);
      expect(cal.tuanKhongLabel, 'Thân - Dậu');
    });

    test('Chu Hy chỉ định hào từ của hào động làm chủ', () {
      final c = KdCast.fromBody(kdFixture('cast_one_moving'));
      expect(c.chuHy.primary?.scope, 'ben_line');
      expect(c.chuHy.primary?.hexagramId, 14);
      expect(c.chuHy.primary?.line, 3);
      expect(c.chuHy.primary?.isLine, isTrue);
      expect(c.chuHy.secondary?.scope, 'bian_guaci');
      expect(c.chuHy.secondary?.isLine, isFalse);
      expect(c.chuHy.ruleSummary, contains('1 hào động'));
    });

    test('Thể – Dụng: có 4 giai đoạn, điểm là số', () {
      final c = KdCast.fromBody(kdFixture('cast_one_moving'));
      expect(c.tiYong.applicable, isTrue);
      expect(c.tiYong.stages?.map((s) => s.key), [
        'benStage',
        'hoLowerStage',
        'hoUpperStage',
        'bianStage',
      ]);
      expect(c.tiYong.stages?.first.fortune, 'Tiểu Cát');
      expect(c.tiYong.stages?.first.score, 0.5);
    });

    test('kinh văn 3 quẻ đi kèm lá quẻ', () {
      final c = KdCast.fromBody(kdFixture('cast_one_moving'));
      expect(c.content.ben?.hexagram.id, 14);
      expect(c.content.ben?.guaci, isNotEmpty);
      expect(c.content.ben?.lines, hasLength(6));
      expect(c.content.ben?.line(3)?.yaoci, isNotEmpty);
      expect(c.content.bian?.hexagram.id, 38);
      expect(c.content.ho?.hexagram.id, 43);
    });

    test('quẻ tĩnh: biến quái trùng bản quái, đọc Quái từ', () {
      final c = KdCast.fromBody(kdFixture('cast_static'));
      expect(c.isStatic, isTrue);
      expect(c.movingLines, isEmpty);
      expect(c.ben.id, 63);
      expect(c.bian.id, 63);
      expect(c.chuHy.primary?.scope, 'ben_guaci');
      expect(c.chuHy.primary?.line, isNull);
      expect(c.tiYong.applicable, isFalse);
      expect(c.tiYong.reason, isNotEmpty);
      expect(c.missingLucThan, ['Thê Tài']);
      expect(c.boardLines[3].isTuanKhong, isTrue);
    });

    test('6 hào đều động: 63 → 64', () {
      final c = KdCast.fromBody(kdFixture('cast_all_moving'));
      expect(c.movingLines, [1, 2, 3, 4, 5, 6]);
      expect([c.ben.id, c.bian.id], [63, 64]);
    });

    test('Mai Hoa theo số và theo giờ nhận đúng phương pháp', () {
      final n = KdCast.fromBody(kdFixture('cast_mai_hoa_numbers'));
      expect(n.method, KdMethod.maiHoaNumbers);
      expect(n.method.isMaiHoa, isTrue);
      expect([n.ben.id, n.bian.id], [58, 54]);
      expect(n.raw['casting']['maiHoaInputs']['upperSum'], 18);
      final t = KdCast.fromBody(kdFixture('cast_mai_hoa_time'));
      expect(t.method, KdMethod.maiHoaTime);
    });

    test('cỏ thi nhận đúng phương pháp và quẻ', () {
      final c = KdCast.fromBody(kdFixture('cast_yarrow'));
      expect(c.method, KdMethod.yarrowStalks);
      expect([c.ben.id, c.bian.id], [52, 56]);
    });

    test('giữ nguyên dữ liệu gốc để lưu vào sổ quẻ', () {
      final body = kdFixture('cast_one_moving');
      final c = KdCast.fromBody(body);
      expect(c.raw, equals(body['data']));
      // Đọc lại từ chính dữ liệu gốc (như khi mở quẻ đã lưu) ra cùng kết quả.
      final again = KdCast.fromJson(c.raw);
      expect(again.ben.id, c.ben.id);
      expect(again.movingLines, c.movingLines);
    });

    test('nhận cả phần data trần lẫn thân đầy đủ', () {
      final body = kdFixture('cast_static');
      expect(KdCast.fromBody(body['data']).ben.id, 63);
      expect(KdCast.fromBody(body).ben.id, 63);
    });

    test('dữ liệu thiếu hào hoặc bản quái → FormatException', () {
      expect(() => KdCast.fromBody({'data': {}}), throwsFormatException);
      expect(() => KdCast.fromBody(null), throwsFormatException);
      final body = kdFixture('cast_static');
      final data = Map<String, dynamic>.from(body['data'] as Map);
      data['casting'] = {
        'method': 'three_coins',
        'lines': [7, 8],
      };
      expect(() => KdCast.fromJson(data), throwsFormatException);
    });

    test('mọi quẻ mẫu đọc được thông tin đủ dùng để vẽ', () {
      for (final name in kdCastFixtures) {
        final c = KdCast.fromBody(kdFixture(name));
        expect(c.lines, hasLength(6), reason: name);
        expect(c.boardLines, hasLength(6), reason: name);
        expect(c.ben.hanVietName, isNotEmpty, reason: name);
        expect(c.calendar.timestamp, isNotNull, reason: name);
        expect(c.benPalace, isNotNull, reason: name);
        expect(c.content.ben, isNotNull, reason: name);
      }
    });
  });

  group('KdHexagramDetail đọc quẻ thư viện', () {
    test('quẻ Càn: 6 hào, Dụng Cửu, quẻ liên quan, nạp giáp', () {
      final d = KdHexagramDetail.fromJson(
        kdFixture('hexagram_1')['data'] as Map<String, dynamic>,
      );
      expect(d.hexagram.id, 1);
      expect(d.lines, hasLength(6));
      expect(d.yong?.label, 'Dụng Cửu');
      expect(d.yong?.yaoci, 'Kiến quần long vô thủ, cát.');
      expect(d.related.ho, 1);
      expect(d.related.thac, 2);
      expect(d.related.tong, 1);
      expect(d.hexagram.palace?.shiLine, 6);
      expect(d.staticNapGiap?.lines, hasLength(6));
      expect(d.guaci, isNotEmpty);
    });

    test('quẻ 14 không có Dụng', () {
      final d = KdHexagramDetail.fromJson(
        kdFixture('hexagram_14')['data'] as Map<String, dynamic>,
      );
      expect(d.hexagram.id, 14);
      expect(d.yong, isNull);
      expect(d.line(7), isNull);
      expect(d.line(1)?.position, 1);
    });
  });

  group('KdCastRequest', () {
    final t = DateTime(2026, 3, 1, 9, 30);

    test('3 đồng xu', () {
      const r = KdCastRequest.threeCoins([7, 8, 9, 6, 7, 8]);
      expect(r.toJson(), {
        'method': 'three_coins',
        'lines': [7, 8, 9, 6, 7, 8],
      });
      expect(r.isComplete, isTrue);
    });

    test('cỏ thi có chế độ', () {
      const r = KdCastRequest.yarrow([7, 8, 9, 6, 7, 8], mode: 'classical');
      expect(r.toJson()['mode'], 'classical');
      expect(r.toJson()['method'], 'yarrow_stalks');
    });

    test('Mai Hoa theo số: bỏ trường thừa, số thứ ba tùy chọn', () {
      const two = KdCastRequest.maiHoaNumbers(18, 26);
      expect(two.toJson(), {
        'method': 'mai_hoa_numbers',
        'firstNumber': 18,
        'secondNumber': 26,
      });
      const three = KdCastRequest.maiHoaNumbers(18, 26, thirdNumber: 5);
      expect(three.toJson()['thirdNumber'], 5);
    });

    test('Mai Hoa theo giờ chỉ cần thời điểm', () {
      final r = KdCastRequest.maiHoaTime(timestamp: t);
      expect(r.toJson()['method'], 'mai_hoa_time');
      expect(
        r.toJson()['timestamp'],
        matches(RegExp(r'^2026-03-01T09:30:00[+-]\d\d:\d\d$')),
      );
      expect(const KdCastRequest.maiHoaTime().toJson(), {
        'method': 'mai_hoa_time',
      });
    });

    test('kiểm tra sơ bộ trước khi gửi', () {
      expect(const KdCastRequest.threeCoins([7, 8]).isComplete, isFalse);
      expect(
        const KdCastRequest.threeCoins([7, 8, 9, 6, 7, 5]).isComplete,
        isFalse,
      );
      expect(const KdCastRequest.maiHoaNumbers(0, 5).isComplete, isFalse);
      expect(const KdCastRequest.maiHoaNumbers(3, 5).isComplete, isTrue);
      expect(
        const KdCastRequest.maiHoaNumbers(3, 5, thirdNumber: 0).isComplete,
        isFalse,
      );
    });

    test('isoWithOffset luôn kèm múi giờ', () {
      expect(
        isoWithOffset(DateTime.utc(2026, 3, 1, 2, 30)),
        '2026-03-01T02:30:00.000Z',
      );
      final local = isoWithOffset(DateTime(2026, 3, 1, 9, 30));
      expect(local, matches(RegExp(r'^2026-03-01T09:30:00[+-]\d\d:\d\d$')));
    });

    test('method.tryParse', () {
      expect(KdMethod.tryParse('yarrow_stalks'), KdMethod.yarrowStalks);
      expect(KdMethod.tryParse('nope'), isNull);
      expect(KdMethod.tryParse(null), isNull);
    });
  });
}
