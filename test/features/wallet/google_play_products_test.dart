import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/wallet/domain/google_play_products.dart';

void main() {
  test('maps backend coin totals to stable Google Play product IDs', () {
    expect(GooglePlayProducts.coinIdForAmount(500), 'coins_starter_500');
    expect(GooglePlayProducts.coinIdForAmount(1100), 'coins_fortune_1100');
    expect(GooglePlayProducts.coinIdForAmount(2900), 'coins_wealth_2900');
    expect(GooglePlayProducts.coinIdForAmount(6200), 'coins_treasure_6200');
    expect(GooglePlayProducts.coinIdForAmount(13000), 'coins_dragon_13000');
  });

  test('does not invent a product ID for an unknown coin amount', () {
    expect(GooglePlayProducts.coinIdForAmount(999), isNull);
  });

  test('maps backend membership codes to stable Google Play product IDs', () {
    expect(GooglePlayProducts.membershipIdForCode('BASIC'), 'membership_basic');
    expect(
      GooglePlayProducts.membershipIdForCode('PREMIUM_MONTHLY'),
      'membership_premium',
    );
    expect(GooglePlayProducts.membershipIdForCode('FREE'), isNull);
    expect(
      GooglePlayProducts.membershipIdForCode('BASIC_MONTHLY'),
      'membership_basic',
    );
    expect(
      GooglePlayProducts.membershipIdForCode('Gói Premium VIP'),
      'membership_premium',
    );
  });

  test('keeps coin and membership product types separate', () {
    expect(GooglePlayProducts.isCoin('coins_starter_500'), isTrue);
    expect(GooglePlayProducts.isMembership('membership_basic'), isTrue);
    expect(GooglePlayProducts.allIds, hasLength(7));
    expect(
      GooglePlayProducts.membershipCodeForProductId('membership_basic'),
      'BASIC',
    );
    expect(
      GooglePlayProducts.membershipCodeForProductId('membership_premium'),
      'PREMIUM_MONTHLY',
    );
  });

  test('parses membership verification state from backend', () {
    final receipt = GooglePlayPurchaseReceipt.fromJson({
      'coinBalance': 4200,
      'coinsGranted': 3000,
      'alreadyProcessed': false,
      'packageCode': 'BASIC',
      'expiryDate': '2026-12-13T00:00:00+07:00',
    });

    expect(receipt.coinBalance, 4200);
    expect(receipt.coinsGranted, 3000);
    expect(receipt.packageCode, 'BASIC');
    expect(receipt.expiryDate, isNotNull);
  });

  test('does not reset the wallet when verification omits a balance', () {
    final receipt = GooglePlayPurchaseReceipt.fromJson({
      'coinsGranted': 6500,
      'packageCode': 'PREMIUM_MONTHLY',
    });

    expect(receipt.coinBalance, isNull);
  });

  test('parses snake case membership verification fields', () {
    final receipt = GooglePlayPurchaseReceipt.fromJson({
      'package_code': 'BASIC',
      'expiry_date': '2026-12-13T00:00:00+07:00',
    });

    expect(receipt.packageCode, 'BASIC');
    expect(receipt.expiryDate, isNotNull);
  });
}
