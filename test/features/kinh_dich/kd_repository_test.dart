import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kinh_dich_repository.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast_request.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_entitlement.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_error.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_interpretation.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_reading.dart';

import 'kd_fixtures.dart';

// Toàn bộ test dùng bộ giả của Dio: không gọi mạng thật. Các phản hồi
// entitlement / interpret / readings dựng tay theo OpenAPI (chưa kiểm chứng
// với máy chủ thật vì cần tài khoản và có trừ Xu).

(DioAdapter, KinhDichRepository) _make() {
  final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
  final adapter = DioAdapter(dio: dio);
  return (adapter, KinhDichRepository(dio));
}

const _entitlementBody = {
  'success': true,
  'data': {
    'authenticated': true,
    'readingCost': 250,
    'pack5Cost': 1000,
    'pack5Credits': 5,
    'coinBalance': 1250,
    'packCredits': 3,
    'nextInterpretCost': 0,
    'nextChargeSource': 'pack_credit',
  },
};

void main() {
  group('API công khai', () {
    test('cast: gửi đúng tham số, đọc ra lá quẻ', () async {
      final (adapter, repo) = _make();
      adapter.onPost(
        '/kinh-dich/cast',
        (s) => s.reply(200, kdFixture('cast_one_moving')),
        data: {
          'method': 'three_coins',
          'lines': [7, 7, 9, 7, 8, 7],
        },
      );
      final cast = await repo.cast(
        const KdCastRequest.threeCoins([7, 7, 9, 7, 8, 7]),
      );
      expect(cast.ben.id, 14);
      expect(cast.bian.id, 38);
    });

    test('hexagrams: 64 quẻ', () async {
      final (adapter, repo) = _make();
      adapter.onGet(
        '/kinh-dich/hexagrams',
        (s) => s.reply(200, kdFixture('hexagrams')),
      );
      final list = await repo.hexagrams();
      expect(list, hasLength(64));
      expect(list.first.id, 1);
    });

    test('hexagrams: danh sách rỗng là lỗi máy chủ', () async {
      final (adapter, repo) = _make();
      adapter.onGet(
        '/kinh-dich/hexagrams',
        (s) => s.reply(200, {'success': true, 'data': []}),
      );
      await expectLater(
        repo.hexagrams(),
        throwsA(
          isA<KdException>().having((e) => e.kind, 'kind', KdErrorKind.server),
        ),
      );
    });

    test('hexagram theo số', () async {
      final (adapter, repo) = _make();
      adapter.onGet(
        '/kinh-dich/hexagrams/14',
        (s) => s.reply(200, kdFixture('hexagram_14')),
      );
      final d = await repo.hexagram(14);
      expect(d.hexagram.id, 14);
      expect(d.lines, hasLength(6));
    });

    test('400 của cast giữ lời máy chủ', () async {
      final (adapter, repo) = _make();
      adapter.onPost(
        '/kinh-dich/cast',
        (s) => s.reply(400, {'success': false, 'error': 'Cần đủ 6 hào'}),
        data: Matchers.any,
      );
      await expectLater(
        repo.cast(const KdCastRequest.threeCoins([7])),
        throwsA(
          isA<KdException>()
              .having((e) => e.kind, 'kind', KdErrorKind.invalidParams)
              .having((e) => e.message, 'message', 'Cần đủ 6 hào'),
        ),
      );
    });

    test(
      'phản hồi hỏng (không phải lá quẻ) → lỗi máy chủ, không ném thô',
      () async {
        final (adapter, repo) = _make();
        adapter.onPost(
          '/kinh-dich/cast',
          (s) => s.reply(200, {'success': true, 'data': {}}),
        );
        await expectLater(
          repo.cast(const KdCastRequest.maiHoaTime()),
          throwsA(isA<KdException>()),
        );
      },
    );
  });

  group('cần đăng nhập', () {
    test('entitlement', () async {
      final (adapter, repo) = _make();
      adapter.onGet(
        '/kinh-dich/entitlement/',
        (s) => s.reply(200, _entitlementBody),
      );
      final e = await repo.entitlement();
      expect(e.nextChargeSource, KdChargeSource.packCredit);
      expect(e.packCredits, 3);
    });

    test('401 → cần đăng nhập', () async {
      final (adapter, repo) = _make();
      adapter.onGet(
        '/kinh-dich/entitlement/',
        (s) => s.reply(401, {'success': false, 'error': 'Unauthorized'}),
      );
      await expectLater(
        repo.entitlement(),
        throwsA(
          isA<KdException>().having(
            (e) => e.kind,
            'kind',
            KdErrorKind.loginRequired,
          ),
        ),
      );
    });

    test('interpret: gửi tham số gieo + câu hỏi, đọc bài luận', () async {
      final (adapter, repo) = _make();
      adapter.onPost(
        '/kinh-dich/interpret/',
        (s) => s.reply(200, {
          'success': true,
          'data': {
            'interpretation': 'Bài luận',
            'coinCost': 250,
            'chargeSource': 'coins',
            'billing': {'authenticated': true, 'coinBalance': 1000},
          },
        }),
        data: {
          'method': 'three_coins',
          'lines': [7, 7, 9, 7, 8, 7],
          'question': 'Có nên nhận việc?',
          'domain': 'auto',
        },
      );
      final r = await repo.interpret(
        const KdInterpretRequest(
          cast: KdCastRequest.threeCoins([7, 7, 9, 7, 8, 7]),
          question: 'Có nên nhận việc?',
        ),
      );
      expect(r.text, 'Bài luận');
      expect(r.billing.coinBalance, 1000);
    });

    test('interpret lỗi 502 có hoàn Xu → nói rõ đã hoàn', () async {
      final (adapter, repo) = _make();
      adapter.onPost(
        '/kinh-dich/interpret/',
        (s) => s.reply(502, {
          'success': false,
          'error': 'AI lỗi',
          'refunded': true,
        }),
        data: Matchers.any,
      );
      await expectLater(
        repo.interpret(
          const KdInterpretRequest(
            cast: KdCastRequest.maiHoaTime(),
            question: 'abc',
          ),
        ),
        throwsA(
          isA<KdException>()
              .having((e) => e.kind, 'kind', KdErrorKind.upstream)
              .having((e) => e.refunded, 'refunded', isTrue)
              .having((e) => e.message, 'message', contains('hoàn lại')),
        ),
      );
    });

    test('interpret 402 mang số Xu thiếu', () async {
      final (adapter, repo) = _make();
      adapter.onPost(
        '/kinh-dich/interpret/',
        (s) => s.reply(402, {
          'success': false,
          'requiredCoins': 250,
          'coinBalance': 100,
          'shortfall': 150,
        }),
        data: Matchers.any,
      );
      await expectLater(
        repo.interpret(
          const KdInterpretRequest(
            cast: KdCastRequest.maiHoaTime(),
            question: 'abc',
          ),
        ),
        throwsA(
          isA<KdException>()
              .having((e) => e.kind, 'kind', KdErrorKind.insufficientCoins)
              .having((e) => e.shortfall, 'shortfall', 150),
        ),
      );
    });

    test('purchasePack5 trả quyền lợi mới', () async {
      final (adapter, repo) = _make();
      adapter.onPost(
        '/kinh-dich/purchase-pack5/',
        (s) => s.reply(200, {
          'success': true,
          'data': {
            'authenticated': true,
            'coinBalance': 250,
            'packCredits': 5,
            'nextChargeSource': 'pack_credit',
          },
        }),
      );
      final e = await repo.purchasePack5();
      expect(e.packCredits, 5);
      expect(e.coinBalance, 250);
    });
  });

  group('sổ quẻ', () {
    final item = {
      'id': 'r1',
      'question': 'Việc mới?',
      'method': 'three_coins',
      'lines': [7, 7, 9, 7, 8, 7],
      'benHexagramId': 14,
      'benHexagramName': 'Hỏa Thiên Đại Hữu',
      'bianHexagramId': 38,
      'bianHexagramName': 'Hỏa Trạch Khuê',
    };

    test('danh sách: gửi bộ lọc, bỏ tham số trống', () async {
      final (adapter, repo) = _make();
      adapter.onGet(
        '/kinh-dich/readings/',
        (s) => s.reply(200, {
          'success': true,
          'items': [item],
          'total': 1,
          'totalAll': 1,
          'page': 2,
          'pageSize': 10,
        }),
        queryParameters: {
          'page': 2,
          'pageSize': 10,
          'domain': 'tai_loc',
          'q': 'việc',
        },
      );
      final page = await repo.readings(
        domain: 'tai_loc',
        method: '',
        query: ' việc ',
        page: 2,
        pageSize: 10,
      );
      expect(page.items.single.id, 'r1');
      expect(page.page, 2);
    });

    test('lưu: gửi đủ trường, trả mã', () async {
      final (adapter, repo) = _make();
      final cast = KdCast.fromBody(kdFixture('cast_one_moving'));
      final request = KdSaveRequest(cast: cast, question: 'Việc mới?');
      adapter.onPost(
        '/kinh-dich/readings/',
        (s) => s.reply(201, {
          'success': true,
          'data': {'id': 'r9'},
        }),
        data: request.toJson(),
      );
      expect(await repo.saveReading(request), 'r9');
    });

    test('lưu: thiếu mã trong phản hồi → lỗi', () async {
      final (adapter, repo) = _make();
      adapter.onPost(
        '/kinh-dich/readings/',
        (s) => s.reply(200, {'success': true, 'data': {}}),
        data: Matchers.any,
      );
      final cast = KdCast.fromBody(kdFixture('cast_one_moving'));
      await expectLater(
        repo.saveReading(KdSaveRequest(cast: cast, question: 'abc')),
        throwsA(isA<KdException>()),
      );
    });

    test('lưu: 413 quá lớn', () async {
      final (adapter, repo) = _make();
      adapter.onPost(
        '/kinh-dich/readings/',
        (s) => s.reply(413, {'success': false, 'error': 'quá lớn'}),
        data: Matchers.any,
      );
      final cast = KdCast.fromBody(kdFixture('cast_one_moving'));
      await expectLater(
        repo.saveReading(KdSaveRequest(cast: cast, question: 'abc')),
        throwsA(
          isA<KdException>().having(
            (e) => e.kind,
            'kind',
            KdErrorKind.tooLarge,
          ),
        ),
      );
    });

    test('mở lại một lá quẻ đã lưu', () async {
      final (adapter, repo) = _make();
      final cast = KdCast.fromBody(kdFixture('cast_one_moving'));
      adapter.onGet(
        '/kinh-dich/readings/r1/',
        (s) => s.reply(200, {
          'success': true,
          'data': {
            ...item,
            'interpretation': 'Bài luận',
            'readingPayload': cast.raw,
          },
        }),
      );
      final d = await repo.reading('r1');
      expect(d.interpretation, 'Bài luận');
      expect(d.cast?.ben.id, 14);
    });

    test('xóa; 404 → không tìm thấy', () async {
      final (adapter, repo) = _make();
      adapter.onDelete(
        '/kinh-dich/readings/r1/',
        (s) => s.reply(200, {'success': true, 'deletedId': 'r1'}),
      );
      adapter.onDelete(
        '/kinh-dich/readings/zz/',
        (s) => s.reply(404, {'success': false, 'error': 'Không tìm thấy'}),
      );
      await repo.deleteReading('r1');
      await expectLater(
        repo.deleteReading('zz'),
        throwsA(
          isA<KdException>().having(
            (e) => e.kind,
            'kind',
            KdErrorKind.notFound,
          ),
        ),
      );
    });

    test('mã có ký tự lạ được mã hóa trong đường dẫn', () async {
      final (adapter, repo) = _make();
      adapter.onDelete(
        '/kinh-dich/readings/a%2Fb/',
        (s) => s.reply(200, {'success': true}),
      );
      await repo.deleteReading('a/b');
    });
  });

  group('lỗi mạng', () {
    test('mất kết nối → offline, quá hạn → timeout', () async {
      final (adapter, repo) = _make();
      adapter.onGet(
        '/kinh-dich/entitlement/',
        (s) => s.throws(
          0,
          DioException(
            requestOptions: RequestOptions(path: '/x'),
            type: DioExceptionType.connectionError,
          ),
        ),
      );
      adapter.onGet(
        '/kinh-dich/hexagrams',
        (s) => s.throws(
          0,
          DioException(
            requestOptions: RequestOptions(path: '/x'),
            type: DioExceptionType.receiveTimeout,
          ),
        ),
      );
      await expectLater(
        repo.entitlement(),
        throwsA(
          isA<KdException>().having((e) => e.kind, 'kind', KdErrorKind.offline),
        ),
      );
      await expectLater(
        repo.hexagrams(),
        throwsA(
          isA<KdException>().having((e) => e.kind, 'kind', KdErrorKind.timeout),
        ),
      );
    });

    test('hủy yêu cầu → cancelled', () async {
      final (adapter, repo) = _make();
      adapter.onGet(
        '/kinh-dich/hexagrams',
        (s) => s.reply(
          200,
          kdFixture('hexagrams'),
          delay: const Duration(seconds: 1),
        ),
      );
      final token = CancelToken();
      final future = repo.hexagrams(cancelToken: token);
      token.cancel();
      await expectLater(
        future,
        throwsA(
          isA<KdException>().having(
            (e) => e.kind,
            'kind',
            KdErrorKind.cancelled,
          ),
        ),
      );
    });
  });
}
