import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:tuvicuatoi/features/phong_thuy/data/phong_thuy_repository.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_entitlement.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_error.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_request.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_room_meta.dart';

import 'pt_fixtures.dart';

// Toàn bộ test dùng bộ giả của Dio: không gọi mạng thật. `advise` và
// `purchase-pack5` TRỪ XU THẬT ở máy chủ nên chỉ được chạy với bộ giả này.

(DioAdapter, PhongThuyRepository) _make() {
  final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
  final adapter = DioAdapter(dio: dio);
  return (adapter, PhongThuyRepository(dio));
}

PtAnalyzeRequest _request(String name) {
  final sent = ptAnalyzeRequest(name);
  return PtAnalyzeRequest(
    facingDeg: (sent['facingDeg'] as num).toDouble(),
    buildYear: sent['buildYear'] as int,
    annualYear: sent['annualYear'] as int,
    birthDate: sent['birthDate'] == null
        ? null
        : DateTime.parse(sent['birthDate'] as String),
    gender: PtGender.parse(sent['gender'] as String?),
  );
}

void main() {
  group('analyze (công khai, miễn phí)', () {
    test('gửi đúng nội dung đã thu và đọc ra tinh bàn', () async {
      final (adapter, repo) = _make();
      final req = _request('analyze_full');
      adapter.onPost(
        '/phong-thuy/analyze',
        (s) => s.reply(200, ptFixtureMap('analyze_full')['response']),
        data: req.toJson(),
      );
      final a = await repo.analyze(req);
      expect(a.scores.total, greaterThan(0));
      expect(a.huyenKhong.palaces, hasLength(9));
    });

    test('lỗi 400 lấy lời máy chủ', () async {
      final (adapter, repo) = _make();
      final err = ptFixtureMap('analyze_error_400');
      adapter.onPost(
        '/phong-thuy/analyze',
        (s) => s.reply(400, err['response'] ?? err),
        data: Matchers.any,
      );
      await expectLater(
        repo.analyze(_request('analyze_full')),
        throwsA(
          isA<PtException>().having(
            (e) => e.kind,
            'kind',
            PtErrorKind.invalidParams,
          ),
        ),
      );
    });

    test('thân rỗng là lỗi máy chủ', () async {
      final (adapter, repo) = _make();
      adapter.onPost(
        '/phong-thuy/analyze',
        (s) => s.reply(200, {'success': true, 'data': {}}),
        data: Matchers.any,
      );
      await expectLater(
        repo.analyze(_request('analyze_full')),
        throwsA(
          isA<PtException>().having((e) => e.kind, 'kind', PtErrorKind.server),
        ),
      );
    });

    test('success:false cùng mã 200 vẫn là lỗi', () async {
      final (adapter, repo) = _make();
      adapter.onPost(
        '/phong-thuy/analyze',
        (s) => s.reply(200, {'success': false, 'error': 'hỏng'}),
        data: Matchers.any,
      );
      await expectLater(
        repo.analyze(_request('analyze_full')),
        throwsA(isA<PtException>()),
      );
    });
  });

  group('entitlement', () {
    test('khách: nhận login_required, không đủ tiền', () async {
      final (adapter, repo) = _make();
      adapter.onGet(
        '/phong-thuy/entitlement/',
        (s) => s.reply(200, ptFixtureMap('entitlement_guest')),
      );
      final e = await repo.entitlement();
      expect(e.authenticated, isFalse);
      expect(e.nextChargeSource, PtChargeSource.loginRequired);
      expect(e.adviseCost, 300);
    });
  });

  group('advise / purchase-pack5 (chỉ bộ giả — tốn Xu thật)', () {
    const base = PtAnalyzeRequest(
      facingDeg: 180,
      buildYear: 2020,
      annualYear: 2026,
    );

    test('advise gửi phòng và ghi chú, đọc bài tư vấn', () async {
      final (adapter, repo) = _make();
      adapter.onPost(
        '/phong-thuy/advise/',
        (s) => s.reply(200, {
          'success': true,
          'data': {
            'advice_for_homeowner': '1. Đánh giá tổng thể: Tốt.',
            'mode': 'ai',
            'analysis': {
              'scores': {'totalScore': 77},
            },
            'evaluatedRooms': <Object>[],
            'coinCost': 300,
            'chargeSource': 'coins',
          },
        }),
        data: {
          ...base.toJson(),
          'propertyType': 'nha_dat',
          'userFocus': 'bố trí bếp',
          'measuredRooms': [
            {'roomType': 'kitchen', 'degree': 225.0},
          ],
        },
      );
      final advice = await repo.advise(
        const PtAdviseRequest(
          analysis: base,
          userFocus: ' bố trí bếp ',
          measuredRooms: [
            PtRoomMeasurement(roomType: PtRoomType.kitchen, degree: 225),
          ],
        ),
      );
      expect(advice.isAi, isTrue);
      expect(advice.totalScore, 77);
      expect(advice.coinCost, 300);
    });

    test('402 thiếu Xu kèm số còn thiếu', () async {
      final (adapter, repo) = _make();
      adapter.onPost(
        '/phong-thuy/advise/',
        (s) => s.reply(402, {
          'success': false,
          'error': 'Không đủ Xu',
          'requiredCoins': 300,
          'coinBalance': 100,
          'shortfall': 200,
          'pack5Cost': 1200,
        }),
        data: Matchers.any,
      );
      await expectLater(
        repo.advise(const PtAdviseRequest(analysis: base)),
        throwsA(
          isA<PtException>()
              .having((e) => e.kind, 'kind', PtErrorKind.insufficientCoins)
              .having((e) => e.shortfall, 'shortfall', 200)
              .having((e) => e.pack5Cost, 'pack5Cost', 1200),
        ),
      );
    });

    test('502 có refunded:true: báo đã hoàn Xu', () async {
      final (adapter, repo) = _make();
      adapter.onPost(
        '/phong-thuy/advise/',
        (s) => s.reply(502, {'success': false, 'refunded': true}),
        data: Matchers.any,
      );
      await expectLater(
        repo.advise(const PtAdviseRequest(analysis: base)),
        throwsA(
          isA<PtException>()
              .having((e) => e.kind, 'kind', PtErrorKind.upstream)
              .having((e) => e.refunded, 'refunded', isTrue)
              .having((e) => e.message, 'message', contains('hoàn')),
        ),
      );
    });

    test('mã lỗi: 401, 422, 429, 500', () async {
      final cases = {
        401: PtErrorKind.loginRequired,
        422: PtErrorKind.outOfScope,
        429: PtErrorKind.rateLimited,
        500: PtErrorKind.server,
      };
      for (final entry in cases.entries) {
        final (adapter, repo) = _make();
        adapter.onPost(
          '/phong-thuy/advise/',
          (s) => s.reply(entry.key, {'success': false}),
          data: Matchers.any,
        );
        await expectLater(
          repo.advise(const PtAdviseRequest(analysis: base)),
          throwsA(
            isA<PtException>().having(
              (e) => e.kind,
              '${entry.key}',
              entry.value,
            ),
          ),
          reason: 'mã ${entry.key}',
        );
      }
    });

    test('mất mạng: báo offline, cho thử lại', () async {
      final (adapter, repo) = _make();
      adapter.onPost(
        '/phong-thuy/advise/',
        (s) => s.throws(
          0,
          DioException(
            requestOptions: RequestOptions(path: '/phong-thuy/advise/'),
            type: DioExceptionType.connectionError,
          ),
        ),
        data: Matchers.any,
      );
      await expectLater(
        repo.advise(const PtAdviseRequest(analysis: base)),
        throwsA(
          isA<PtException>()
              .having((e) => e.kind, 'kind', PtErrorKind.offline)
              .having((e) => e.canRetry, 'canRetry', isTrue),
        ),
      );
    });

    test('purchase-pack5 đọc quyền lợi mới (bộ giả)', () async {
      final (adapter, repo) = _make();
      adapter.onPost(
        '/phong-thuy/purchase-pack5/',
        (s) => s.reply(200, {
          'success': true,
          'data': {
            'authenticated': true,
            'adviseCost': 300,
            'pack5Cost': 1200,
            'coinBalance': 50,
            'packCredits': 5,
            'nextAdviseCost': 0,
            'nextChargeSource': 'pack_credit',
          },
        }),
        data: Matchers.any,
      );
      final e = await repo.purchasePack5();
      expect(e.packCredits, 5);
      expect(e.nextChargeSource, PtChargeSource.packCredit);
    });
  });
}
