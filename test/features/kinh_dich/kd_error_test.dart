import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_error.dart';

DioException _http(int status, Object? body, {Map<String, List<String>>? h}) {
  final req = RequestOptions(path: '/kinh-dich/interpret/');
  return DioException(
    requestOptions: req,
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: req,
      statusCode: status,
      data: body,
      headers: Headers.fromMap(h ?? {}),
    ),
  );
}

DioException _net(DioExceptionType type) => DioException(
  requestOptions: RequestOptions(path: '/x'),
  type: type,
);

void main() {
  group('KdException.fromResponse', () {
    test('400 giữ nguyên lời của máy chủ', () {
      final e = KdException.fromResponse(400, {
        'success': false,
        'error': 'Cần đủ 6 hào',
        'code': 'INVALID_PARAMS',
      });
      expect(e.kind, KdErrorKind.invalidParams);
      expect(e.message, 'Cần đủ 6 hào');
      expect(e.code, 'INVALID_PARAMS');
      expect(e.canRetry, isFalse);
    });

    test('400 không có lời máy chủ → lời mặc định', () {
      final e = KdException.fromResponse(400, null);
      expect(e.kind, KdErrorKind.invalidParams);
      expect(e.message, isNotEmpty);
    });

    test('401 → cần đăng nhập, bỏ qua lời tiếng Anh của máy chủ', () {
      final e = KdException.fromResponse(401, {'error': 'Unauthorized'});
      expect(e.kind, KdErrorKind.loginRequired);
      expect(e.message, contains('đăng nhập'));
    });

    test('402 → thiếu Xu, mang số Xu cần / đang có / thiếu', () {
      final e = KdException.fromResponse(402, {
        'error': 'Insufficient',
        'requiredCoins': 250,
        'coinBalance': 100,
        'shortfall': 150,
      });
      expect(e.kind, KdErrorKind.insufficientCoins);
      expect(e.requiredCoins, 250);
      expect(e.coinBalance, 100);
      expect(e.shortfall, 150);
      expect(e.canRetry, isFalse);
    });

    test('404 và 413', () {
      expect(KdException.fromResponse(404, null).kind, KdErrorKind.notFound);
      expect(KdException.fromResponse(413, null).kind, KdErrorKind.tooLarge);
    });

    test('422 ngoài phạm vi: giữ lời máy chủ, được hoàn Xu thì nói rõ', () {
      final e = KdException.fromResponse(422, {
        'error': 'Câu hỏi nằm ngoài phạm vi Kinh Dịch.',
        'refunded': true,
      });
      expect(e.kind, KdErrorKind.outOfScope);
      expect(e.refunded, isTrue);
      expect(e.message, startsWith('Câu hỏi nằm ngoài phạm vi Kinh Dịch.'));
      expect(e.message, endsWith('Xu của bạn đã được hoàn lại.'));
    });

    test('lời đã nhắc "hoàn" thì không nói lặp', () {
      final e = KdException.fromResponse(422, {
        'error': 'Ngoài phạm vi. Đã hoàn Xu.',
        'refunded': true,
      });
      expect(e.message, 'Ngoài phạm vi. Đã hoàn Xu.');
    });

    test('429 cho thử lại và mang thời gian chờ', () {
      final e = KdException.fromResponse(
        429,
        null,
        retryAfter: const Duration(seconds: 30),
      );
      expect(e.kind, KdErrorKind.rateLimited);
      expect(e.retryAfter, const Duration(seconds: 30));
      expect(e.canRetry, isTrue);
    });

    test('502/503/504 → dịch vụ bận; 500 → lỗi máy chủ; 0 → không rõ', () {
      for (final s in [502, 503, 504]) {
        expect(KdException.fromResponse(s, null).kind, KdErrorKind.upstream);
      }
      expect(KdException.fromResponse(500, null).kind, KdErrorKind.server);
      expect(KdException.fromResponse(0, null).kind, KdErrorKind.unknown);
      expect(KdException.fromResponse(502, '<html>').canRetry, isTrue);
    });

    test('lỗi có hoàn Xu ở 502 vẫn báo đã hoàn', () {
      final e = KdException.fromResponse(502, {'refunded': true});
      expect(e.refunded, isTrue);
      expect(e.message, contains('hoàn lại'));
    });
  });

  group('KdException.fromDio', () {
    test('đọc mã HTTP và thân phản hồi', () {
      final e = KdException.fromDio(
        _http(402, {'requiredCoins': 250, 'shortfall': 50}),
      );
      expect(e.kind, KdErrorKind.insufficientCoins);
      expect(e.shortfall, 50);
    });

    test('Retry-After (giây) của 429', () {
      final e = KdException.fromDio(
        _http(
          429,
          null,
          h: {
            'retry-after': ['12'],
          },
        ),
      );
      expect(e.retryAfter, const Duration(seconds: 12));
    });

    test('Retry-After không hợp lệ bị bỏ qua', () {
      final e = KdException.fromDio(
        _http(
          429,
          null,
          h: {
            'retry-after': ['soon'],
          },
        ),
      );
      expect(e.retryAfter, isNull);
    });

    test('lỗi mạng: quá hạn, mất mạng, hủy', () {
      expect(
        KdException.fromDio(_net(DioExceptionType.connectionTimeout)).kind,
        KdErrorKind.timeout,
      );
      expect(
        KdException.fromDio(_net(DioExceptionType.receiveTimeout)).kind,
        KdErrorKind.timeout,
      );
      expect(
        KdException.fromDio(_net(DioExceptionType.connectionError)).kind,
        KdErrorKind.offline,
      );
      final cancel = KdException.fromDio(_net(DioExceptionType.cancel));
      expect(cancel.kind, KdErrorKind.cancelled);
      expect(cancel.canRetry, isFalse);
    });

    test('lỗi không rõ (không có phản hồi) → unknown, cho thử lại', () {
      final e = KdException.fromDio(_net(DioExceptionType.unknown));
      expect(e.kind, KdErrorKind.unknown);
      expect(e.canRetry, isTrue);
    });
  });

  test('mọi loại lỗi đều có lời tiếng Việt mặc định', () {
    for (final k in KdErrorKind.values) {
      expect(KdException.of(k).message, isNotEmpty, reason: '$k');
    }
    final r = KdException.of(KdErrorKind.upstream, refunded: true);
    expect(r.message, endsWith('Xu của bạn đã được hoàn lại.'));
    expect(r.toString(), r.message);
  });
}
