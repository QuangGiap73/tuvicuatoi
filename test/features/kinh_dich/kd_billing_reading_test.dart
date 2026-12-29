import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast_request.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_entitlement.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_interpretation.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_reading.dart';

import 'kd_fixtures.dart';

// LƯU Ý: các JSON dưới đây dựng tay theo OpenAPI của máy chủ (chưa gọi thật vì
// cần tài khoản đăng nhập / trừ Xu). Khi có mẫu thật, thay vào test/fixtures.

void main() {
  group('KdEntitlement', () {
    test('khách chưa đăng nhập', () {
      final e = KdEntitlement.fromJson({
        'authenticated': false,
        'readingCost': 250,
        'pack5Cost': 1000,
        'pack5Credits': 5,
        'nextChargeSource': 'login_required',
      });
      expect(e.authenticated, isFalse);
      expect(e.nextChargeSource, KdChargeSource.loginRequired);
      expect(e.readingCost, 250);
    });

    test('đủ Xu thì luận giải được; thiếu thì tính số Xu thiếu', () {
      final enough = KdEntitlement.fromJson({
        'authenticated': true,
        'coinBalance': 300,
        'nextInterpretCost': 250,
        'nextChargeSource': 'coins',
      });
      expect(enough.canAffordNext, isTrue);
      expect(enough.shortfall, 0);
      final poor = KdEntitlement.fromJson({
        'authenticated': true,
        'coinBalance': 100,
        'nextInterpretCost': 250,
        'nextChargeSource': 'coins',
      });
      expect(poor.canAffordNext, isFalse);
      expect(poor.shortfall, 150);
    });

    test('còn lượt gói 5 hoặc hội viên thì miễn phí, dù số dư 0', () {
      for (final src in ['pack_credit', 'membership_free', 'unlimited']) {
        final e = KdEntitlement.fromJson({
          'authenticated': true,
          'coinBalance': 0,
          'packCredits': 3,
          'nextInterpretCost': 0,
          'nextChargeSource': src,
        });
        expect(e.nextChargeSource.isFree, isTrue, reason: src);
        expect(e.canAffordNext, isTrue, reason: src);
        expect(e.shortfall, 0, reason: src);
      }
    });

    test('nguồn trừ lạ → unknown, JSON rỗng không ném lỗi', () {
      expect(KdChargeSource.parse('x'), KdChargeSource.unknown);
      expect(KdChargeSource.parse(null), KdChargeSource.unknown);
      final e = KdEntitlement.fromJson(const {});
      expect(e.readingCost, 250);
      expect(e.pack5Cost, 1000);
      expect(e.authenticated, isFalse);
    });
  });

  group('KdInterpretRequest', () {
    test('gửi đủ tham số gieo + câu hỏi + lĩnh vực + giới tính', () {
      final r = KdInterpretRequest(
        cast: const KdCastRequest.threeCoins([7, 7, 9, 7, 8, 7]),
        question: '  Có nên nhận việc mới?  ',
        domain: KdDomain.congDanh,
        gender: KdGender.female,
      );
      expect(r.toJson(), {
        'method': 'three_coins',
        'lines': [7, 7, 9, 7, 8, 7],
        'question': 'Có nên nhận việc mới?',
        'domain': 'cong_danh',
        'gender': 'nu',
      });
    });

    test('không chọn giới tính thì không gửi trường gender', () {
      final r = KdInterpretRequest(
        cast: const KdCastRequest.maiHoaNumbers(3, 5),
        question: 'abc',
      );
      expect(r.toJson().containsKey('gender'), isFalse);
      expect(r.toJson()['domain'], 'auto');
    });

    test('độ dài câu hỏi 3–500 ký tự (bỏ khoảng trắng hai đầu)', () {
      expect(kdIsValidQuestion('ab'), isFalse);
      expect(kdIsValidQuestion('  ab  '), isFalse);
      expect(kdIsValidQuestion('abc'), isTrue);
      expect(kdIsValidQuestion('a' * 500), isTrue);
      expect(kdIsValidQuestion('a' * 501), isFalse);
    });

    test('lĩnh vực: đủ 8 giá trị, parse đúng', () {
      expect(KdDomain.values, hasLength(8));
      expect(KdDomain.tryParse('tinh_duyen'), KdDomain.tinhDuyen);
      expect(KdDomain.tryParse('zzz'), isNull);
    });
  });

  group('KdInterpretation', () {
    final body = {
      'success': true,
      'data': {
        'interpretation': 'Quẻ cho thấy…',
        'model': 'm',
        'mode': 'chu_hy',
        'inferredDomain': 'tai_loc',
        'domainLabel': 'Tài lộc',
        'domainAutoDetected': true,
        'coinCost': 250,
        'chargeSource': 'coins',
        'billing': {
          'authenticated': true,
          'coinBalance': 750,
          'packCredits': 0,
          'nextInterpretCost': 250,
          'nextChargeSource': 'coins',
        },
      },
    };

    test('đọc bài luận và số dư mới', () {
      final i = KdInterpretation.fromBody(body);
      expect(i.text, 'Quẻ cho thấy…');
      expect(i.isEmpty, isFalse);
      expect(i.domain, KdDomain.taiLoc);
      expect(i.domainAutoDetected, isTrue);
      expect(i.coinCost, 250);
      expect(i.chargeSource, KdChargeSource.coins);
      expect(i.billing.coinBalance, 750);
    });

    test('bài luận trống được nhận ra', () {
      final i = KdInterpretation.fromBody({
        'data': {'interpretation': '   '},
      });
      expect(i.isEmpty, isTrue);
    });
  });

  group('Sổ quẻ', () {
    final cast = KdCast.fromBody(kdFixture('cast_one_moving'));

    test('KdSaveRequest gửi đúng trường, kèm nguyên dữ liệu lá quẻ', () {
      final r = KdSaveRequest(
        cast: cast,
        question: ' Việc mới? ',
        domain: KdDomain.congDanh,
        interpretation: 'Bài luận',
      ).toJson();
      expect(r['question'], 'Việc mới?');
      expect(r['domain'], 'cong_danh');
      expect(r['domainLabel'], 'Công danh & Sự nghiệp');
      expect(r['method'], 'three_coins');
      expect(r['lines'], [7, 7, 9, 7, 8, 7]);
      expect(r['benHexagramId'], 14);
      expect(r['bianHexagramId'], 38);
      expect(r['readingPayload'], same(cast.raw));
      expect(r['interpretation'], 'Bài luận');
      expect(r['castAt'], matches(RegExp(r'[+-]\d\d:\d\d$|Z$')));
      expect(r.containsKey('id'), isFalse);
    });

    test('lĩnh vực auto không gửi lên; có id thì ghi đè bản cũ', () {
      final r = KdSaveRequest(
        cast: cast,
        question: 'abc',
        domain: KdDomain.auto,
        id: 'r1',
      ).toJson();
      expect(r.containsKey('domain'), isFalse);
      expect(r['id'], 'r1');
      expect(r.containsKey('interpretation'), isFalse);
    });

    final item = {
      'id': 'r1',
      'question': 'Việc mới?',
      'method': 'three_coins',
      'lines': [7, 7, 9, 7, 8, 7],
      'benHexagramId': 14,
      'benHexagramName': 'Hỏa Thiên Đại Hữu',
      'bianHexagramId': 38,
      'bianHexagramName': 'Hỏa Trạch Khuê',
      'domain': 'cong_danh',
      'domainLabel': 'Công danh',
      'hasInterpretation': true,
      'castAt': '2026-03-01T09:30:00+07:00',
      'createdAt': '2026-03-01T02:31:00Z',
    };

    test('KdReadingSummary', () {
      final s = KdReadingSummary.fromJson(item);
      expect(s.id, 'r1');
      expect(s.method, KdMethod.threeCoins);
      expect(s.lines, [7, 7, 9, 7, 8, 7]);
      expect(s.changes, isTrue);
      expect(s.domain, KdDomain.congDanh);
      expect(s.hasInterpretation, isTrue);
      expect(s.castAt?.toUtc(), DateTime.utc(2026, 3, 1, 2, 30));
    });

    test('quẻ không biến: changes = false', () {
      final s = KdReadingSummary.fromJson({...item, 'bianHexagramId': 14});
      expect(s.changes, isFalse);
    });

    test('KdReadingPage: đếm, phân trang, hasMore', () {
      final p = KdReadingPage.fromJson({
        'items': [item, item],
        'total': 5,
        'totalAll': 9,
        'page': 1,
        'pageSize': 2,
        'countsByDomain': {'cong_danh': 3, 'tai_loc': 2},
        'countsByMethod': {'three_coins': 5},
      });
      expect(p.items, hasLength(2));
      expect(p.total, 5);
      expect(p.totalAll, 9);
      expect(p.hasMore, isTrue);
      expect(p.countsByDomain['cong_danh'], 3);
      final last = KdReadingPage.fromJson({
        'items': [item],
        'total': 5,
        'page': 3,
        'pageSize': 2,
      });
      expect(last.hasMore, isFalse);
      expect(KdReadingPage.fromJson(const {}).items, isEmpty);
    });

    test('KdReadingDetail mở lại lá quẻ đã lưu từ readingPayload', () {
      final d = KdReadingDetail.fromBody({
        'success': true,
        'data': {
          ...item,
          'interpretation': 'Bài luận',
          'readingPayload': cast.raw,
        },
      });
      expect(d.interpretation, 'Bài luận');
      expect(d.cast?.ben.id, 14);
      expect(d.cast?.movingLines, [3]);
    });

    test('payload hỏng vẫn xem được câu hỏi và bài luận', () {
      final d = KdReadingDetail.fromJson({
        ...item,
        'interpretation': 'Bài luận',
        'readingPayload': {'casting': {}},
      });
      expect(d.cast, isNull);
      expect(d.summary.question, 'Việc mới?');
      expect(d.interpretation, 'Bài luận');
    });
  });
}
