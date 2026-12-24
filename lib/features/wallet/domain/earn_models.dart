/// Thông tin giới thiệu bạn bè trong `earn-coins/info` (`referralInfo`).
class ReferralInfo {
  const ReferralInfo({
    this.code = '',
    this.rewardPerInvite = 0,
    this.totalInvited = 0,
    this.totalCoinsEarned = 0,
    this.isActive = true,
  });

  final String code;
  final int rewardPerInvite;
  final int totalInvited;
  final int totalCoinsEarned;
  final bool isActive;

  bool get hasCode => code.trim().isNotEmpty;

  factory ReferralInfo.fromJson(Map<String, dynamic> json) => ReferralInfo(
    code: json['referralCode']?.toString().trim() ?? '',
    rewardPerInvite: _int(json['rewardPerInvite']),
    totalInvited: _int(json['totalInvited']),
    totalCoinsEarned: _int(json['totalCoinsEarned']),
    isActive: json['isActive'] != false,
  );

  @override
  bool operator ==(Object other) =>
      other is ReferralInfo &&
      other.code == code &&
      other.rewardPerInvite == rewardPerInvite &&
      other.totalInvited == totalInvited &&
      other.totalCoinsEarned == totalCoinsEarned &&
      other.isActive == isActive;

  @override
  int get hashCode => Object.hash(
    code,
    rewardPerInvite,
    totalInvited,
    totalCoinsEarned,
    isActive,
  );
}

/// Hạn mức xem video nhận Xu trong ngày (`GET /monetization/ads/config/`).
class RewardedAdConfig {
  const RewardedAdConfig({
    this.isEnabled = false,
    this.rewardCoins = 0,
    this.dailyLimit = 0,
    this.watchedToday = 0,
    this.remainingToday = 0,
    this.cooldownRemainingSeconds = 0,
    this.minWatchSeconds = 0,
  });

  final bool isEnabled;
  final int rewardCoins;
  final int dailyLimit;
  final int watchedToday;
  final int remainingToday;
  final int cooldownRemainingSeconds;
  final int minWatchSeconds;

  /// Còn lượt xem hôm nay và không phải chờ giữa hai lượt.
  bool get canWatch =>
      isEnabled && remainingToday > 0 && cooldownRemainingSeconds <= 0;

  factory RewardedAdConfig.fromJson(Map<String, dynamic> json) =>
      RewardedAdConfig(
        isEnabled: json['isEnabled'] == true,
        rewardCoins: _int(json['rewardCoins']),
        dailyLimit: _int(json['dailyLimit']),
        watchedToday: _int(json['watchedToday']),
        remainingToday: _int(json['remainingToday']),
        cooldownRemainingSeconds: _int(json['cooldownRemainingSeconds']),
        minWatchSeconds: _int(json['minWatchSeconds']),
      );

  @override
  bool operator ==(Object other) =>
      other is RewardedAdConfig &&
      other.isEnabled == isEnabled &&
      other.rewardCoins == rewardCoins &&
      other.dailyLimit == dailyLimit &&
      other.watchedToday == watchedToday &&
      other.remainingToday == remainingToday &&
      other.cooldownRemainingSeconds == cooldownRemainingSeconds &&
      other.minWatchSeconds == minWatchSeconds;

  @override
  int get hashCode => Object.hash(
    isEnabled,
    rewardCoins,
    dailyLimit,
    watchedToday,
    remainingToday,
    cooldownRemainingSeconds,
    minWatchSeconds,
  );
}

int _int(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;
