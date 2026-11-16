class GooglePlayProducts {
  const GooglePlayProducts._();

  static const starter500 = 'coins_starter_500';
  static const fortune1100 = 'coins_fortune_1100';
  static const wealth2900 = 'coins_wealth_2900';
  static const treasure6200 = 'coins_treasure_6200';
  static const dragon13000 = 'coins_dragon_13000';
  static const membershipBasic = 'membership_basic';
  static const membershipPremium = 'membership_premium';

  static const coinIds = <String>{
    starter500,
    fortune1100,
    wealth2900,
    treasure6200,
    dragon13000,
  };

  static const membershipIds = <String>{membershipBasic, membershipPremium};

  static const allIds = <String>{...coinIds, ...membershipIds};

  static bool isCoin(String productId) => coinIds.contains(productId);

  static bool isMembership(String productId) =>
      membershipIds.contains(productId);

  static String? membershipCodeForProductId(String productId) =>
      switch (productId) {
        membershipBasic => 'BASIC',
        membershipPremium => 'PREMIUM_MONTHLY',
        _ => null,
      };

  static String? coinIdForAmount(int totalCoins) => switch (totalCoins) {
    500 => starter500,
    1100 => fortune1100,
    2900 => wealth2900,
    6200 => treasure6200,
    13000 => dragon13000,
    _ => null,
  };

  static String? membershipIdForCode(String code) {
    final normalized = code.trim().toUpperCase().replaceAll('-', '_');
    if (normalized == 'BASIC' ||
        normalized == 'BASIC_MONTHLY' ||
        normalized.contains('GÓI BASIC')) {
      return membershipBasic;
    }
    if (normalized == 'PREMIUM' ||
        normalized == 'PREMIUM_MONTHLY' ||
        normalized.contains('PREMIUM')) {
      return membershipPremium;
    }
    return null;
  }
}

class GooglePlayPurchaseReceipt {
  const GooglePlayPurchaseReceipt({
    required this.coinBalance,
    required this.coinsGranted,
    required this.alreadyProcessed,
    this.packageCode,
    this.expiryDate,
  });

  final int? coinBalance;
  final int coinsGranted;
  final bool alreadyProcessed;
  final String? packageCode;
  final DateTime? expiryDate;

  factory GooglePlayPurchaseReceipt.fromJson(Map<String, dynamic> json) =>
      GooglePlayPurchaseReceipt(
        coinBalance: (json['coinBalance'] as num?)?.toInt(),
        coinsGranted: (json['coinsGranted'] as num?)?.toInt() ?? 0,
        alreadyProcessed: json['alreadyProcessed'] == true,
        packageCode: (json['packageCode'] ?? json['package_code'])?.toString(),
        expiryDate: DateTime.tryParse(
          (json['expiryDate'] ?? json['expiry_date'])?.toString() ?? '',
        ),
      );
}
