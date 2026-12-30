import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_advice.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_entitlement.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_error.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_request.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_room_meta.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_room_rating.dart';

import 'pt_fixtures.dart';

void main() {
  group('Thông số gửi lên', () {
    test('analyze: bỏ trường trống; ngày sinh chỉ gửi khi có cả giới tính', () {
      const bare = PtAnalyzeRequest(
        facingDeg: 180,
        buildYear: 2020,
        annualYear: 2026,
      );
      expect(bare.toJson(), {
        'facingDeg': 180.0,
        'buildYear': 2020,
        'annualYear': 2026,
      });
      final onlyDate = PtAnalyzeRequest(
        facingDeg: 90,
        buildYear: 2020,
        annualYear: 2026,
        birthDate: DateTime(1995, 1, 15),
      );
      expect(onlyDate.toJson().containsKey('birthDate'), isFalse);
      expect(onlyDate.toJson().containsKey('gender'), isFalse);
      final full = PtAnalyzeRequest(
        facingDeg: 90.5,
        buildYear: 2020,
        annualYear: 2026,
        birthDate: DateTime(1995, 1, 5),
        gender: PtGender.nu,
        loanDauIssueCodes: const ['LD_XA_NGANG'],
        explicitVan: 9,
        forceTheQuai: false,
      );
      expect(full.toJson(), {
        'facingDeg': 90.5,
        'buildYear': 2020,
        'annualYear': 2026,
        'birthDate': '1995-01-05',
        'gender': 'nu',
        'loanDauIssueCodes': ['LD_XA_NGANG'],
        'explicitVan': 9,
        'forceTheQuai': false,
      });
    });

    test('gửi đúng dạng của mẫu đã thu (analyze_full)', () {
      final sent = ptAnalyzeRequest('analyze_full');
      final req = PtAnalyzeRequest(
        facingDeg: (sent['facingDeg'] as num).toDouble(),
        buildYear: sent['buildYear'] as int,
        annualYear: sent['annualYear'] as int,
        birthDate: DateTime.parse(sent['birthDate'] as String),
        gender: PtGender.parse(sent['gender'] as String),
        loanDauIssueCodes: (sent['loanDauIssueCodes'] as List).cast<String>(),
      );
      expect(req.toJson(), sent);
    });

    test('so sánh theo giá trị (để gộp yêu cầu giống nhau)', () {
      PtAnalyzeRequest make([int year = 2020]) => PtAnalyzeRequest(
        facingDeg: 180,
        buildYear: year,
        annualYear: 2026,
        loanDauIssueCodes: const ['LD_XA_NGANG'],
      );
      expect(make(), make());
      expect(make().hashCode, make().hashCode);
      expect(make(), isNot(make(2021)));
    });

    test('advise: ghi chú cắt khoảng trắng và 300 ký tự, tối đa 5 phòng', () {
      const base = PtAnalyzeRequest(
        facingDeg: 180,
        buildYear: 2020,
        annualYear: 2026,
      );
      final json = PtAdviseRequest(
        analysis: base,
        propertyType: PtPropertyType.chungCu,
        userFocus: '  ${'a' * 400}  ',
        measuredRooms: [
          for (final t in PtRoomType.values)
            PtRoomMeasurement(roomType: t, degree: 10),
          const PtRoomMeasurement(roomType: PtRoomType.altar, degree: 20),
        ],
      ).toJson();
      expect((json['userFocus'] as String).length, 300);
      expect(json['propertyType'], 'chung_cu');
      expect(json['measuredRooms'], hasLength(5));
      expect((json['measuredRooms'] as List).first, {
        'roomType': 'living_room',
        'degree': 10.0,
      });
      final empty = const PtAdviseRequest(analysis: base).toJson();
      expect(empty.containsKey('userFocus'), isFalse);
      expect(empty.containsKey('measuredRooms'), isFalse);
      expect(empty['propertyType'], 'nha_dat');
    });
  });

  group('Quyền lợi và biểu phí', () {
    test('khách: máy chủ trả login_required, cần đăng nhập', () {
      final e = PtEntitlement.fromJson(
        Map<String, dynamic>.from(
          ptFixtureMap('entitlement_guest')['data'] as Map,
        ),
      );
      expect(e.authenticated, isFalse);
      expect(e.adviseCost, 300);
      expect(e.pack5Cost, 1200);
      expect(e.pack5Credits, 5);
      expect(e.nextChargeSource, PtChargeSource.loginRequired);
      expect(e.nextChargeSource.needsLogin, isTrue);
      expect(e.nextChargeSource.isFree, isFalse);
      expect(PtChargeSource.parse('guest').needsLogin, isTrue);
    });

    test('đăng nhập có combo: lượt kế tiếp miễn phí', () {
      final e = PtEntitlement.fromJson(const {
        'authenticated': true,
        'adviseCost': 300,
        'pack5Cost': 1200,
        'pack5Credits': 5,
        'pack5Vnd': 24000,
        'coinBalance': 1200,
        'packCredits': 2,
        'membershipTier': 'FREE',
        'nextAdviseCost': 0,
        'nextChargeSource': 'pack_credit',
      });
      expect(e.nextChargeSource.isFree, isTrue);
      expect(e.canAffordNext, isTrue);
      expect(e.shortfall, 0);
      expect(e.pack5Vnd, 24000);
    });

    test('hết lượt, thiếu Xu: tính đúng số Xu còn thiếu', () {
      final e = PtEntitlement.fromJson(const {
        'authenticated': true,
        'coinBalance': 100,
        'nextAdviseCost': 300,
        'nextChargeSource': 'coins',
      });
      expect(e.canAffordNext, isFalse);
      expect(e.shortfall, 200);
      final rich = PtEntitlement.fromJson(const {
        'coinBalance': 900,
        'nextAdviseCost': 300,
        'nextChargeSource': 'coins',
      });
      expect(rich.canAffordNext, isTrue);
      expect(rich.shortfall, 0);
    });

    test('nguồn lạ và dữ liệu rỗng không ném lỗi', () {
      expect(PtChargeSource.parse('abc'), PtChargeSource.unknown);
      final e = PtEntitlement.fromJson(const {});
      expect(e.adviseCost, 300);
      expect(e.pack5Cost, 1200);
      expect(e.authenticated, isFalse);
    });
  });

  group('Kết quả tư vấn AI (ví dụ trong tài liệu API)', () {
    test('đọc bài, phòng đã đánh giá và quyền lợi mới nhất', () {
      final a = PtAdvice.fromJson(const {
        'advice_for_homeowner':
            '1. Đánh giá tổng thể độ hài hòa của ngôi nhà hiện tại: Tốt.\n\n2. Các góc "vàng" trong nhà nên tận dụng năm nay: Góc Nam.',
        'mode': 'ai',
        'model': 'gemini-2.5-flash',
        'analysis': {
          'scores': {'totalScore': 77},
        },
        'evaluatedRooms': [
          {
            'roomType': 'kitchen',
            'roomName': 'Phòng bếp',
            'degree': 225,
            'direction': 'Tây Nam',
            'rating': 'RAT_TOT',
            'ratingLabel': 'Rất tốt',
            'isCompatibleWithAge': true,
          },
          {
            'roomType': 'bedroom',
            'roomName': 'Phòng ngủ',
            'degree': 180,
            'direction': 'Nam',
            'rating': 'NEN_DIEU_CHINH',
            'ratingLabel': 'Nên điều chỉnh',
            'isCompatibleWithAge': false,
          },
        ],
        'coinCost': 300,
        'chargeSource': 'coins',
        'billing': {
          'authenticated': true,
          'adviseCost': 300,
          'pack5Cost': 1200,
          'coinBalance': 900,
          'packCredits': 0,
          'nextAdviseCost': 300,
          'nextChargeSource': 'coins',
        },
      });
      expect(a.isAi, isTrue);
      expect(a.sections, hasLength(2));
      expect(a.totalScore, 77);
      expect(a.coinCost, 300);
      expect(a.chargeSource, PtChargeSource.coins);
      expect(a.rooms.map((r) => r.rating), [
        PtRating.ratTot,
        PtRating.nenDieuChinh,
      ]);
      expect(a.rooms.last.isCompatibleWithAge, isFalse);
      expect(a.billing!.coinBalance, 900);
    });

    test('phản hồi tối thiểu không ném lỗi', () {
      final a = PtAdvice.fromJson(const {});
      expect(a.sections, isEmpty);
      expect(a.billing, isNull);
      expect(a.isAi, isFalse);
    });
  });

  group('Ánh xạ lỗi', () {
    PtException of(int status, [Map<String, Object?> body = const {}]) =>
        PtException.fromResponse(status, body);

    test('mỗi mã HTTP ra đúng loại lỗi', () {
      expect(of(400).kind, PtErrorKind.invalidParams);
      expect(of(401).kind, PtErrorKind.loginRequired);
      expect(of(402).kind, PtErrorKind.insufficientCoins);
      expect(of(413).kind, PtErrorKind.tooLarge);
      expect(of(422).kind, PtErrorKind.outOfScope);
      expect(of(429).kind, PtErrorKind.rateLimited);
      expect(of(502).kind, PtErrorKind.upstream);
      expect(of(503).kind, PtErrorKind.upstream);
      expect(of(500).kind, PtErrorKind.server);
      expect(of(418).kind, PtErrorKind.unknown);
    });

    test('400 và 422 giữ lời máy chủ; mã khác dùng lời của app', () {
      expect(
        of(400, {'error': 'Góc phương vị không hợp lệ: NaN'}).message,
        'Góc phương vị không hợp lệ: NaN',
      );
      expect(of(422, {'error': 'Ngoài phạm vi.'}).message, 'Ngoài phạm vi.');
      expect(
        of(502, {'error': 'Lỗi kết nối nội bộ XYZ'}).message,
        isNot(contains('XYZ')),
      );
    });

    test('lỗi 400 thật của mẫu đã thu', () {
      final fx = ptFixtureMap('analyze_error_400');
      final e = PtException.fromResponse(fx['status'] as int, fx['body']);
      expect(e.kind, PtErrorKind.invalidParams);
      expect(e.message, isNotEmpty);
    });

    test('402: số Xu cần, đang có, còn thiếu và giá combo', () {
      final e = of(402, {
        'code': 'INSUFFICIENT_COINS',
        'error': 'Số dư không đủ',
        'requiredCoins': 300,
        'coinBalance': 100,
        'shortfall': 200,
        'pack5Cost': 1200,
      });
      expect(e.requiredCoins, 300);
      expect(e.coinBalance, 100);
      expect(e.shortfall, 200);
      expect(e.pack5Cost, 1200);
      expect(e.code, 'INSUFFICIENT_COINS');
      expect(e.canRetry, isFalse);
    });

    test('đã hoàn Xu: nói rõ một lần, không lặp khi máy chủ đã nói', () {
      final a = of(502, {'refunded': true});
      expect(a.refunded, isTrue);
      expect(a.message, contains('hoàn lại'));
      expect(a.canRetry, isTrue);
      final b = of(422, {
        'error': 'Ngoài phạm vi, Xu đã được hoàn.',
        'refunded': true,
      });
      expect('hoàn'.allMatches(b.message), hasLength(1));
    });

    test('lỗi mạng của Dio: hủy, hết giờ, mất mạng, Retry-After', () {
      DioException net(DioExceptionType t) =>
          DioException(requestOptions: RequestOptions(), type: t);
      expect(
        PtException.fromDio(net(DioExceptionType.cancel)).kind,
        PtErrorKind.cancelled,
      );
      expect(
        PtException.fromDio(net(DioExceptionType.receiveTimeout)).kind,
        PtErrorKind.timeout,
      );
      expect(
        PtException.fromDio(net(DioExceptionType.connectionError)).kind,
        PtErrorKind.offline,
      );
      final limited = PtException.fromDio(
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(),
            statusCode: 429,
            headers: Headers.fromMap({
              'retry-after': ['30'],
            }),
            data: const {'success': false},
          ),
        ),
      );
      expect(limited.kind, PtErrorKind.rateLimited);
      expect(limited.retryAfter, const Duration(seconds: 30));
    });
  });
}
