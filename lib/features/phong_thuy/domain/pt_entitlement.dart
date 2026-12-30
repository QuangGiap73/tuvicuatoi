import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';

/// Nguồn sẽ bị trừ cho lượt tư vấn kế tiếp (thứ tự máy chủ ưu tiên).
enum PtChargeSource {
  /// Khách chưa đăng nhập (máy chủ trả `login_required`; tài liệu ghi `guest`).
  loginRequired('login_required'),
  guest('guest'),
  unlimited('unlimited'),
  membershipFree('membership_free'),
  packCredit('pack_credit'),
  coins('coins'),
  unknown('');

  const PtChargeSource(this.api);

  final String api;

  static PtChargeSource parse(String? api) {
    for (final s in values) {
      if (s.api == api && s != unknown) return s;
    }
    return unknown;
  }

  /// Lượt kế tiếp không tốn Xu.
  bool get isFree =>
      this == unlimited || this == membershipFree || this == packCredit;

  /// Cần đăng nhập trước khi tư vấn.
  bool get needsLogin => this == loginRequired || this == guest;
}

/// Quyền lợi và biểu phí tư vấn Phong Thủy AI của người dùng.
@immutable
class PtEntitlement {
  const PtEntitlement({
    required this.authenticated,
    required this.adviseCost,
    required this.pack5Cost,
    required this.pack5Credits,
    required this.coinBalance,
    required this.packCredits,
    required this.nextAdviseCost,
    required this.nextChargeSource,
    this.membershipTier = '',
    this.monthlyFreeLimit = 0,
    this.monthlyFreeUsed = 0,
    this.monthlyFreeRemaining = 0,
    this.isUnlimited = false,
    this.pack5Vnd,
  });

  /// Đọc `data` của `entitlement`, `data` của `purchase-pack5` hoặc `billing`
  /// của `advise` (ba nơi dùng chung các trường này; trường thiếu có giá trị
  /// mặc định an toàn).
  factory PtEntitlement.fromJson(Map<String, dynamic> json) => PtEntitlement(
    authenticated: jsonBool(json['authenticated']),
    adviseCost: jsonInt(json['adviseCost'], 300),
    pack5Cost: jsonInt(json['pack5Cost'], 1200),
    pack5Credits: jsonInt(json['pack5Credits'], 5),
    coinBalance: jsonInt(json['coinBalance']),
    packCredits: jsonInt(json['packCredits']),
    nextAdviseCost: jsonInt(json['nextAdviseCost']),
    nextChargeSource: PtChargeSource.parse(
      jsonStringOrNull(json['nextChargeSource']),
    ),
    membershipTier: jsonString(json['membershipTier']),
    monthlyFreeLimit: jsonInt(json['monthlyFreeLimit']),
    monthlyFreeUsed: jsonInt(json['monthlyFreeUsed']),
    monthlyFreeRemaining: jsonInt(json['monthlyFreeRemaining']),
    isUnlimited: jsonBool(json['isUnlimited']),
    pack5Vnd: jsonIntOrNull(json['pack5Vnd']),
  );

  /// Giá một lượt lẻ (Xu), giá combo và số lượt trong combo.
  final int adviseCost;
  final int pack5Cost;
  final int pack5Credits;
  final bool authenticated;
  final int coinBalance;

  /// Lượt combo còn lại.
  final int packCredits;

  /// Xu phải trả cho lượt kế tiếp (0 nếu dùng lượt miễn phí / combo) và nguồn trừ.
  final int nextAdviseCost;
  final PtChargeSource nextChargeSource;
  final String membershipTier;
  final int monthlyFreeLimit;
  final int monthlyFreeUsed;
  final int monthlyFreeRemaining;
  final bool isUnlimited;
  final int? pack5Vnd;

  /// Đủ Xu cho lượt kế tiếp (lượt miễn phí / combo luôn đủ).
  bool get canAffordNext =>
      nextChargeSource.isFree || coinBalance >= nextAdviseCost;

  /// Số Xu còn thiếu để mua một lượt lẻ (0 nếu đủ).
  int get shortfall {
    final missing = nextAdviseCost - coinBalance;
    return nextChargeSource.isFree || missing < 0 ? 0 : missing;
  }
}
