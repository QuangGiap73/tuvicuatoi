import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';

/// Nguồn sẽ bị trừ cho lượt luận giải kế tiếp (thứ tự máy chủ ưu tiên).
enum KdChargeSource {
  loginRequired('login_required'),
  unlimited('unlimited'),
  membershipFree('membership_free'),
  packCredit('pack_credit'),
  coins('coins'),
  unknown('');

  const KdChargeSource(this.api);

  final String api;

  static KdChargeSource parse(String? api) {
    for (final s in values) {
      if (s.api == api && s != unknown) return s;
    }
    return unknown;
  }

  /// Lượt kế tiếp không tốn Xu.
  bool get isFree =>
      this == unlimited || this == membershipFree || this == packCredit;
}

/// Quyền lợi và biểu phí luận giải Kinh Dịch AI của người dùng.
@immutable
class KdEntitlement {
  const KdEntitlement({
    required this.authenticated,
    required this.readingCost,
    required this.pack5Cost,
    required this.pack5Credits,
    required this.coinBalance,
    required this.packCredits,
    required this.nextInterpretCost,
    required this.nextChargeSource,
    this.membershipTier = '',
    this.monthlyFreeLimit = 0,
    this.monthlyFreeUsed = 0,
    this.monthlyFreeRemaining = 0,
    this.isUnlimited = false,
    this.pack5Vnd,
  });

  /// Đọc `data` của `entitlement` hoặc `billing` của `interpret` (hai nơi dùng
  /// chung các trường này).
  factory KdEntitlement.fromJson(Map<String, dynamic> json) => KdEntitlement(
    authenticated: jsonBool(json['authenticated']),
    readingCost: jsonInt(json['readingCost'], 250),
    pack5Cost: jsonInt(json['pack5Cost'], 1000),
    pack5Credits: jsonInt(json['pack5Credits'], 5),
    coinBalance: jsonInt(json['coinBalance']),
    packCredits: jsonInt(json['packCredits']),
    nextInterpretCost: jsonInt(json['nextInterpretCost']),
    nextChargeSource: KdChargeSource.parse(
      jsonStringOrNull(json['nextChargeSource']),
    ),
    membershipTier: jsonString(json['membershipTier']),
    monthlyFreeLimit: jsonInt(json['monthlyFreeLimit']),
    monthlyFreeUsed: jsonInt(json['monthlyFreeUsed']),
    monthlyFreeRemaining: jsonInt(json['monthlyFreeRemaining']),
    isUnlimited: jsonBool(json['isUnlimited']),
    pack5Vnd: jsonIntOrNull(json['pack5Vnd']),
  );

  /// Giá một lượt lẻ (Xu).
  final int readingCost;

  /// Giá combo và số lượt trong combo.
  final int pack5Cost;
  final int pack5Credits;
  final bool authenticated;
  final int coinBalance;

  /// Lượt combo còn lại.
  final int packCredits;

  /// Phí lượt kế tiếp (0 nếu miễn phí) và nguồn bị trừ.
  final int nextInterpretCost;
  final KdChargeSource nextChargeSource;
  final String membershipTier;
  final int monthlyFreeLimit;
  final int monthlyFreeUsed;
  final int monthlyFreeRemaining;
  final bool isUnlimited;
  final int? pack5Vnd;

  /// Đủ Xu cho lượt kế tiếp (hoặc lượt kế tiếp miễn phí).
  bool get canAffordNext =>
      nextChargeSource.isFree || coinBalance >= nextInterpretCost;

  /// Còn thiếu bao nhiêu Xu cho lượt kế tiếp (0 nếu đủ).
  int get shortfall => nextChargeSource.isFree
      ? 0
      : (nextInterpretCost - coinBalance).clamp(0, 1 << 30);
}
