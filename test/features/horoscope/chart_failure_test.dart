import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/horoscope/domain/chart_failure.dart';

void main() {
  test('parses an explicit insufficient coin response from backend', () {
    final failure = ChartFailure.fromResponse({
      'error': {
        'code': 'INSUFFICIENT_COINS',
        'message': 'Không đủ Xu để lập lá số.',
        'requiredCoins': 100,
        'coinBalance': 20,
      },
    }, statusCode: 400);

    expect(failure.isInsufficientCoins, isTrue);
    expect(failure.requiredCoins, 100);
    expect(failure.coinBalance, 20);
  });

  test('treats payment-required status as insufficient coins', () {
    final failure = ChartFailure.fromResponse({
      'message': 'Bạn cần nạp thêm Xu.',
      'cost': 100,
      'balance': 0,
    }, statusCode: 402);

    expect(failure.isInsufficientCoins, isTrue);
    expect(failure.requiredCoins, 100);
    expect(failure.coinBalance, 0);
  });

  test('does not turn an unrelated chart error into a payment prompt', () {
    final failure = ChartFailure.fromResponse({
      'error': {
        'code': 'INVALID_BIRTH_DATE',
        'message': 'Ngày sinh không hợp lệ.',
      },
    }, statusCode: 400);

    expect(failure.isInsufficientCoins, isFalse);
  });
}
