import 'package:flutter/foundation.dart';

import '../../home/domain/home_greeting.dart' show formatCoins;
import 'palm_json.dart';

/// Chuẩn hoá mã người nhập: bỏ khoảng trắng thừa, viết hoa, tối đa 40 ký tự
/// (giới hạn của máy chủ).
String normalizeCouponCode(String raw) {
  final code = raw.trim().toUpperCase();
  return code.length <= palmCouponMaxLength
      ? code
      : code.substring(0, palmCouponMaxLength);
}

const palmCouponMaxLength = 40;

/// Một mã ưu đãi dùng chung của Ví Xu (`GET /billing/coin-vouchers`).
///
/// Máy chủ chỉ mô tả mã; số Xu được giảm thật do `coin-quote` tính. App chỉ
/// dùng mô tả này để gợi ý mã và báo trước khi đơn chưa đủ điều kiện.
@immutable
class PalmVoucher {
  const PalmVoucher({
    required this.code,
    required this.name,
    required this.discountType,
    required this.discountValue,
    required this.applicableTo,
    required this.minOrderCoins,
    required this.maxDiscountCoins,
    required this.isPersonal,
    this.validUntil,
  });

  factory PalmVoucher.fromJson(Map<String, dynamic> json) => PalmVoucher(
    code: normalizeCouponCode(jsonString(json['code'])),
    name: jsonString(json['name']),
    discountType: jsonString(json['discount_type']).toLowerCase(),
    discountValue: jsonInt(json['discount_value']),
    applicableTo: jsonString(json['applicable_to']).toLowerCase(),
    minOrderCoins: jsonInt(json['min_order_coins']),
    maxDiscountCoins: jsonInt(json['max_discount_coins']),
    isPersonal: jsonBool(json['is_personal']),
    validUntil: DateTime.tryParse(jsonString(json['valid_until'])),
  );

  final String code;
  final String name;
  final String discountType;
  final int discountValue;
  final String applicableTo;
  final int minOrderCoins;
  final int maxDiscountCoins;

  /// Mã tặng riêng cho tài khoản này.
  final bool isPersonal;
  final DateTime? validUntil;

  bool isExpired(DateTime now) {
    final end = validUntil;
    return end != null && end.isBefore(now);
  }

  /// Danh mục chung của Chỉ Tay và Giấc Mơ: mã chỉ dành cho Giấc Mơ không có
  /// ích khi mở khóa chỉ tay.
  bool get isDreamOnly =>
      applicableTo.contains('dream') || applicableTo.contains('giac_mo');

  bool get _isPercent =>
      discountType.contains('percent') || discountType.contains('%');

  /// "Giảm 20%", "Giảm 100 Xu"; loại giảm lạ thì không đoán số.
  String get benefit {
    if (discountValue <= 0) return 'Ưu đãi';
    if (_isPercent) return 'Giảm $discountValue%';
    if (discountType.contains('fixed') || discountType.contains('amount')) {
      return 'Giảm ${formatCoins(discountValue)} Xu';
    }
    return 'Ưu đãi';
  }

  /// Lý do chưa dùng được cho đơn [subtotalCoins] Xu, `null` nếu dùng được.
  String? ineligibleReason(int subtotalCoins) {
    if (minOrderCoins > 0 && subtotalCoins < minOrderCoins) {
      return 'Đơn từ ${formatCoins(minOrderCoins)} Xu';
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is PalmVoucher &&
      other.code == code &&
      other.name == name &&
      other.discountType == discountType &&
      other.discountValue == discountValue &&
      other.minOrderCoins == minOrderCoins;

  @override
  int get hashCode =>
      Object.hash(code, name, discountType, discountValue, minOrderCoins);
}

/// Mã đã được áp trong một báo giá (`vouchers[]` của `coin-quote`).
@immutable
class PalmAppliedVoucher {
  const PalmAppliedVoucher({
    required this.code,
    required this.name,
    required this.discountCoins,
  });

  factory PalmAppliedVoucher.fromJson(Map<String, dynamic> json) =>
      PalmAppliedVoucher(
        code: jsonString(json['code']),
        name: jsonString(json['name']),
        discountCoins: jsonInt(json['discount_coins']),
      );

  final String code;
  final String name;
  final int discountCoins;
}
