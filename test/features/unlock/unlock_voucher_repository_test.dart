import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:tuvicuatoi/features/unlock/data/voucher_repository.dart';
import 'package:tuvicuatoi/features/unlock/domain/unlock_request.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late VoucherRepository repository;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
    adapter = DioAdapter(dio: dio, matcher: const FullHttpRequestMatcher());
    repository = VoucherRepository(dio);
  });

  test('gửi mã, khoá tính năng và giá gốc tới endpoint validate', () async {
    adapter.onPost(
      '/monetization/vouchers/validate/',
      (server) => server.reply(200, {
        'success': true,
        'voucher': {
          'code': 'GIAM50XU',
          'discountCoins': 50,
          'finalCost': 50,
          'message': 'Giảm 50 Xu',
        },
      }),
      data: {
        'code': 'GIAM50XU',
        'featureKey': 'READING_SECTION',
        'originalCost': 100,
      },
    );

    final quote = await repository.validate(
      code: ' GIAM50XU ',
      featureKey: UnlockRequest.readingSection,
      originalCost: 100,
    );

    expect(quote.code, 'GIAM50XU');
    expect(quote.discountCoins, 50);
    expect(quote.finalCost, 50);
  });

  test('lỗi của máy chủ dạng {error:{message}} được trả nguyên văn', () async {
    adapter.onPost(
      '/monetization/vouchers/validate/',
      (server) => server.reply(400, {
        'success': false,
        'error': {'code': 'EXPIRED', 'message': 'Mã đã hết hạn.'},
      }),
      data: {
        'code': 'CU',
        'featureKey': 'READING_SECTION',
        'originalCost': 100,
      },
    );

    expect(
      repository.validate(
        code: 'CU',
        featureKey: UnlockRequest.readingSection,
        originalCost: 100,
      ),
      throwsA(
        isA<VoucherException>().having(
          (e) => e.message,
          'message',
          'Mã đã hết hạn.',
        ),
      ),
    );
  });

  test('UnlockRequest tính số phải trả và số dư còn lại', () {
    const request = UnlockRequest(title: 'x', originalCost: 100, balance: 250);
    expect(request.payable(50), 50);
    expect(request.payable(500), 0, reason: 'không âm');
    expect(request.balanceAfter(50), 200);
    expect(
      const UnlockRequest(
        title: 'x',
        originalCost: 100,
        balance: 30,
      ).balanceAfter(100),
      -70,
      reason: 'âm nghĩa là thiếu Xu',
    );
  });
}
