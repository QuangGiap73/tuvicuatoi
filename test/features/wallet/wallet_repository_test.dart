import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:tuvicuatoi/features/wallet/data/wallet_repository.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late WalletRepository repository;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
    adapter = DioAdapter(dio: dio, matcher: const FullHttpRequestMatcher());
    repository = WalletRepository(dio);
  });

  test('loads a single payment order status', () async {
    adapter.onGet(
      '/monetization/orders/PAY123/',
      (server) => server.reply(200, {
        'success': true,
        'order': {
          'id': 'PAY123',
          'orderCode': 123456,
          'status': 'SUCCESS',
          'productType': 'COIN',
          'productName': 'Gói Khởi Đầu',
          'amount': 9999,
          'coinsGranted': 500,
        },
        'user': {'coinBalance': 1500},
      }),
    );

    final order = await repository.getOrder(orderId: 'PAY123');

    expect(order.isSuccess, isTrue);
    expect(order.coinBalance, 1500);
    expect(order.coinsGranted, 500);
  });

  test('loads and sorts payment order history newest first', () async {
    adapter.onGet(
      '/monetization/my-orders/',
      (server) => server.reply(200, {
        'success': true,
        'orders': [
          {
            'id': 'old',
            'statusRaw': 'SUCCESS',
            'createdAt': '28/10/2026 10:00',
          },
          {
            'id': 'new',
            'statusRaw': 'PENDING',
            'createdAt': '29/10/2026 10:00',
          },
        ],
      }),
    );

    final orders = await repository.getMyOrders();

    expect(orders.map((order) => order.id), ['new', 'old']);
  });

  test('loads feature costs from the dedicated pricing endpoint', () async {
    adapter.onGet(
      '/monetization/feature-costs/',
      (server) => server.reply(200, {
        'success': true,
        'costs': {'ai_chat': 120, 'saved_chart': 100, 'invalid': null},
      }),
    );

    final costs = await repository.getFeatureCosts();

    expect(costs.costOf('ai_chat', fallback: 100), 120);
    expect(costs.costOf('missing', fallback: 75), 75);
    expect(costs.values, isNot(contains('invalid')));
  });

  test('loads coin packages together with transfer settings', () async {
    adapter.onGet(
      '/monetization/coin-packages/',
      (server) => server.reply(200, {
        'success': true,
        'coinPackages': [
          {
            'id': 'coin-500',
            'name': 'Túi Khởi Đầu',
            'coinsAmount': 500,
            'bonusCoins': 0,
            'totalCoins': 500,
            'price': 9999,
          },
        ],
        'paymentSetting': {
          'bankName': 'MB Bank',
          'accountNumber': '080820048888',
          'accountHolder': 'NGUYEN VAN A',
          'transferSyntaxPrefix': 'TUVI',
        },
      }),
    );

    final catalog = await repository.getPackageCatalog();

    expect(catalog.packages.single.id, 'coin-500');
    expect(catalog.paymentSetting.hasBankDetails, isTrue);
    expect(catalog.paymentSetting.accountNumber, '080820048888');
    expect(catalog.paymentSetting.transferSyntaxPrefix, 'TUVI');
  });

  test('verifies a Google Play purchase token with backend', () async {
    adapter.onPost(
      '/monetization/mobile-purchases/verify/',
      (server) => server.reply(200, {
        'success': true,
        'purchase': {
          'coinBalance': 1600,
          'coinsGranted': 500,
          'alreadyProcessed': false,
        },
      }),
      data: {
        'platform': 'android',
        'productId': 'coins_starter_500',
        'purchaseToken': 'purchase-token',
        'orderId': 'GPA.1234-5678',
      },
    );

    final receipt = await repository.verifyGooglePlayPurchase(
      productId: 'coins_starter_500',
      purchaseToken: 'purchase-token',
      orderId: 'GPA.1234-5678',
    );

    expect(receipt.coinBalance, 1600);
    expect(receipt.coinsGranted, 500);
    expect(receipt.alreadyProcessed, isFalse);
  });

  test('verifies an Apple StoreKit transaction with backend', () async {
    adapter.onPost(
      '/monetization/apple-purchases/verify/',
      (server) => server.reply(200, {
        'success': true,
        'productId': 'membership_basic',
        'transactionId': '2000000849182736',
        'environment': 'Sandbox',
        'coinBalance': 4600,
        'coinsGranted': 3000,
        'packageCode': 'BASIC',
        'expiryDate': '2026-12-17T00:00:00+07:00',
        'alreadyProcessed': false,
      }),
      data: {
        'productId': 'membership_basic',
        'transactionId': '2000000849182736',
      },
    );

    final receipt = await repository.verifyApplePurchase(
      productId: 'membership_basic',
      transactionId: '2000000849182736',
    );

    expect(receipt.coinBalance, 4600);
    expect(receipt.coinsGranted, 3000);
    expect(receipt.packageCode, 'BASIC');
    expect(receipt.expiryDate, isNotNull);
    expect(receipt.alreadyProcessed, isFalse);
  });
}
