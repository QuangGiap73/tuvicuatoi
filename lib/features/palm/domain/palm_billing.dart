import 'package:flutter/foundation.dart';

import 'palm_coupon.dart';
import 'palm_json.dart';
import 'palm_reading.dart';

/// Một gói mở khóa đang bán (`GET /billing/products`). Mọi gói hiện nay đều
/// mở theo cả lần quét (4 chủ đề), không có gói mở từng chủ đề hay từng hồi.
@immutable
class PalmProduct {
  const PalmProduct({
    required this.skuCode,
    required this.name,
    required this.description,
    required this.priceVnd,
    required this.coinCost,
    required this.includesRoyalPdf,
    required this.includesAvatarFrames,
    required this.isAlreadyUnlocked,
  });

  factory PalmProduct.fromJson(Map<String, dynamic> json) => PalmProduct(
    skuCode: jsonString(json['sku_code']),
    name: jsonString(json['name_vi']),
    description: jsonString(json['description_vi']),
    priceVnd: jsonInt(json['unit_price_vnd']),
    coinCost: jsonInt(json['coin_cost']),
    includesRoyalPdf: jsonBool(json['includes_royal_pdf']),
    includesAvatarFrames: jsonBool(json['includes_avatar_frames']),
    isAlreadyUnlocked: jsonBool(json['is_already_unlocked']),
  );

  final String skuCode;
  final String name;
  final String description;
  final int priceVnd;
  final int coinCost;
  final bool includesRoyalPdf;
  final bool includesAvatarFrames;
  final bool isAlreadyUnlocked;
}

/// Báo giá mở khóa bằng Ví Xu (`POST /billing/coin-quote`). Giá do máy chủ
/// tính, app không tự suy ra.
@immutable
class PalmCoinQuote {
  const PalmCoinQuote({
    required this.skuCode,
    required this.subtotalCoins,
    required this.discountCoins,
    required this.totalCoins,
    required this.balance,
    required this.alreadyUnlocked,
    this.vouchers = const [],
  });

  factory PalmCoinQuote.fromJson(Map<String, dynamic> json) => PalmCoinQuote(
    skuCode: jsonString(json['sku_code']),
    subtotalCoins: jsonInt(json['subtotal_coins']),
    discountCoins: jsonInt(json['discount_coins']),
    totalCoins: jsonInt(json['total_coins']),
    balance: jsonInt(json['balance']),
    alreadyUnlocked: jsonBool(json['already_unlocked']),
    vouchers: jsonMaps(
      json['vouchers'],
    ).map(PalmAppliedVoucher.fromJson).toList(),
  );

  final String skuCode;
  final int subtotalCoins;
  final int discountCoins;
  final int totalCoins;
  final int balance;
  final bool alreadyUnlocked;

  /// Các mã ưu đãi máy chủ đã tính vào báo giá.
  final List<PalmAppliedVoucher> vouchers;

  /// Số dư sau khi trả; âm nghĩa là còn thiếu Xu.
  int get balanceAfter => balance - totalCoins;
  bool get canAfford => balance >= totalCoins;
}

/// Kết quả thanh toán (`POST /billing/coin-checkout`).
@immutable
class PalmCheckout {
  const PalmCheckout({
    required this.success,
    required this.balance,
    required this.isUnlockedFull,
    required this.hasRoyalPdf,
    this.reading,
  });

  factory PalmCheckout.fromJson(Map<String, dynamic> json) {
    final interpret = jsonMap(json['interpret_data']);
    return PalmCheckout(
      success: jsonBool(json['success']),
      balance: jsonInt(json['balance']),
      isUnlockedFull: jsonBool(json['is_unlocked_full']),
      hasRoyalPdf: jsonBool(json['has_royal_pdf']),
      // Máy chủ trả luôn bài luận giải đầy đủ; thiếu thì màn kết quả tải lại.
      reading: interpret.isEmpty ? null : PalmReading.fromJson(interpret),
    );
  }

  final bool success;

  /// Số dư Xu sau khi trừ.
  final int balance;
  final bool isUnlockedFull;
  final bool hasRoyalPdf;
  final PalmReading? reading;
}
