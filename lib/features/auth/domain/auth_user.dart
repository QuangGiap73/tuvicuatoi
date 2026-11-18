class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.coinBalance,
    required this.isPremium,
    required this.role,
    required this.authProvider,
    this.displayName,
    this.phone,
    this.birthDate,
    this.birthTime,
    this.gender,
    this.memberSince,
    this.avatarUrl,
    this.packageName,
    this.packageCode,
    this.packageBadge,
    this.premiumExpiryDate,
    this.hasPassword = false,
    this.unlimitedCoins = false,
    this.dailyAiQuestionsLeft,
    this.dailyQuestionsUsed,
    this.aiDailyLimit,
    this.maxAiQuestions,
    this.hasUnlimitedAi = false,
    this.hasAiChatHistory = false,
    this.savedChartsCount,
    this.maxSavedCharts,
    this.hasUnlimitedSavedCharts = false,
    this.hasDeepInterpretation = false,
    this.hasPdfExport = false,
    this.hasPriorityServer = false,
    this.referralCode,
  });

  final String id;
  final String email;
  final String fullName;
  final String? displayName;
  final String? phone;
  final String? birthDate;
  final String? birthTime;
  final String? gender;
  final String? memberSince;
  final int coinBalance;
  final bool isPremium;
  final String role;
  final String authProvider;
  final String? avatarUrl;
  final String? packageName;
  final String? packageCode;
  final String? packageBadge;
  final String? premiumExpiryDate;
  final bool hasPassword;
  final bool unlimitedCoins;
  final int? dailyAiQuestionsLeft;
  final int? dailyQuestionsUsed;
  final int? aiDailyLimit;
  final int? maxAiQuestions;
  final bool hasUnlimitedAi;
  final bool hasAiChatHistory;
  final int? savedChartsCount;
  final int? maxSavedCharts;
  final bool hasUnlimitedSavedCharts;
  final bool hasDeepInterpretation;
  final bool hasPdfExport;
  final bool hasPriorityServer;
  final String? referralCode;

  AuthUser withAvatarUrl(String value) => AuthUser(
    id: id,
    email: email,
    fullName: fullName,
    coinBalance: coinBalance,
    isPremium: isPremium,
    role: role,
    authProvider: authProvider,
    displayName: displayName,
    phone: phone,
    birthDate: birthDate,
    birthTime: birthTime,
    gender: gender,
    memberSince: memberSince,
    avatarUrl: value,
    packageName: packageName,
    packageCode: packageCode,
    packageBadge: packageBadge,
    premiumExpiryDate: premiumExpiryDate,
    hasPassword: hasPassword,
    unlimitedCoins: unlimitedCoins,
    dailyAiQuestionsLeft: dailyAiQuestionsLeft,
    dailyQuestionsUsed: dailyQuestionsUsed,
    aiDailyLimit: aiDailyLimit,
    maxAiQuestions: maxAiQuestions,
    hasUnlimitedAi: hasUnlimitedAi,
    hasAiChatHistory: hasAiChatHistory,
    savedChartsCount: savedChartsCount,
    maxSavedCharts: maxSavedCharts,
    hasUnlimitedSavedCharts: hasUnlimitedSavedCharts,
    hasDeepInterpretation: hasDeepInterpretation,
    hasPdfExport: hasPdfExport,
    hasPriorityServer: hasPriorityServer,
    referralCode: referralCode,
  );

  AuthUser withProfileDetails({
    required String fullName,
    required String phone,
    required String birthDate,
    required String birthTime,
    required String gender,
  }) => AuthUser(
    id: id,
    email: email,
    fullName: fullName,
    coinBalance: coinBalance,
    isPremium: isPremium,
    role: role,
    authProvider: authProvider,
    displayName: displayName,
    phone: phone,
    birthDate: birthDate,
    birthTime: birthTime,
    gender: gender,
    memberSince: memberSince,
    avatarUrl: avatarUrl,
    packageName: packageName,
    packageCode: packageCode,
    packageBadge: packageBadge,
    premiumExpiryDate: premiumExpiryDate,
    hasPassword: hasPassword,
    unlimitedCoins: unlimitedCoins,
    dailyAiQuestionsLeft: dailyAiQuestionsLeft,
    dailyQuestionsUsed: dailyQuestionsUsed,
    aiDailyLimit: aiDailyLimit,
    maxAiQuestions: maxAiQuestions,
    hasUnlimitedAi: hasUnlimitedAi,
    hasAiChatHistory: hasAiChatHistory,
    savedChartsCount: savedChartsCount,
    maxSavedCharts: maxSavedCharts,
    hasUnlimitedSavedCharts: hasUnlimitedSavedCharts,
    hasDeepInterpretation: hasDeepInterpretation,
    hasPdfExport: hasPdfExport,
    hasPriorityServer: hasPriorityServer,
    referralCode: referralCode,
  );

  AuthUser withAiUsage({
    int? coinBalance,
    int? dailyAiQuestionsLeft,
    int? dailyQuestionsUsed,
    int? aiDailyLimit,
    bool? hasUnlimitedAi,
  }) => AuthUser(
    id: id,
    email: email,
    fullName: fullName,
    coinBalance: coinBalance ?? this.coinBalance,
    isPremium: isPremium,
    role: role,
    authProvider: authProvider,
    displayName: displayName,
    phone: phone,
    birthDate: birthDate,
    birthTime: birthTime,
    gender: gender,
    memberSince: memberSince,
    avatarUrl: avatarUrl,
    packageName: packageName,
    packageCode: packageCode,
    packageBadge: packageBadge,
    premiumExpiryDate: premiumExpiryDate,
    hasPassword: hasPassword,
    unlimitedCoins: unlimitedCoins,
    dailyAiQuestionsLeft: dailyAiQuestionsLeft ?? this.dailyAiQuestionsLeft,
    dailyQuestionsUsed: dailyQuestionsUsed ?? this.dailyQuestionsUsed,
    aiDailyLimit: aiDailyLimit ?? this.aiDailyLimit,
    maxAiQuestions: aiDailyLimit ?? maxAiQuestions,
    hasUnlimitedAi: hasUnlimitedAi ?? this.hasUnlimitedAi,
    hasAiChatHistory: hasAiChatHistory,
    savedChartsCount: savedChartsCount,
    maxSavedCharts: maxSavedCharts,
    hasUnlimitedSavedCharts: hasUnlimitedSavedCharts,
    hasDeepInterpretation: hasDeepInterpretation,
    hasPdfExport: hasPdfExport,
    hasPriorityServer: hasPriorityServer,
    referralCode: referralCode,
  );

  AuthUser withChartSave({
    int? coinBalance,
    int? savedChartsCount,
    int? maxSavedCharts,
  }) => AuthUser(
    id: id,
    email: email,
    fullName: fullName,
    coinBalance: coinBalance ?? this.coinBalance,
    isPremium: isPremium,
    role: role,
    authProvider: authProvider,
    displayName: displayName,
    phone: phone,
    birthDate: birthDate,
    birthTime: birthTime,
    gender: gender,
    memberSince: memberSince,
    avatarUrl: avatarUrl,
    packageName: packageName,
    packageCode: packageCode,
    packageBadge: packageBadge,
    premiumExpiryDate: premiumExpiryDate,
    hasPassword: hasPassword,
    unlimitedCoins: unlimitedCoins,
    dailyAiQuestionsLeft: dailyAiQuestionsLeft,
    dailyQuestionsUsed: dailyQuestionsUsed,
    aiDailyLimit: aiDailyLimit,
    maxAiQuestions: maxAiQuestions,
    hasUnlimitedAi: hasUnlimitedAi,
    hasAiChatHistory: hasAiChatHistory,
    savedChartsCount: savedChartsCount ?? this.savedChartsCount,
    maxSavedCharts: maxSavedCharts ?? this.maxSavedCharts,
    hasUnlimitedSavedCharts: hasUnlimitedSavedCharts,
    hasDeepInterpretation: hasDeepInterpretation,
    hasPdfExport: hasPdfExport,
    hasPriorityServer: hasPriorityServer,
    referralCode: referralCode,
  );

  AuthUser withMembership({required String packageCode, DateTime? expiryDate}) {
    final normalized = packageCode.trim().toUpperCase();
    final premium = normalized.contains('PREMIUM');
    final basic = normalized.contains('BASIC');
    if (!premium && !basic) return this;
    return AuthUser(
      id: id,
      email: email,
      fullName: fullName,
      coinBalance: coinBalance,
      isPremium: true,
      role: role,
      authProvider: authProvider,
      displayName: displayName,
      phone: phone,
      birthDate: birthDate,
      birthTime: birthTime,
      gender: gender,
      memberSince: memberSince,
      avatarUrl: avatarUrl,
      packageName: premium ? 'Gói Premium VIP' : 'Gói Basic',
      packageCode: normalized,
      packageBadge: premium ? 'PREMIUM VIP' : 'BASIC',
      premiumExpiryDate: expiryDate?.toIso8601String() ?? premiumExpiryDate,
      hasPassword: hasPassword,
      unlimitedCoins: unlimitedCoins,
      dailyAiQuestionsLeft: dailyAiQuestionsLeft,
      dailyQuestionsUsed: dailyQuestionsUsed,
      aiDailyLimit: aiDailyLimit,
      maxAiQuestions: maxAiQuestions,
      hasUnlimitedAi: hasUnlimitedAi,
      hasAiChatHistory: hasAiChatHistory,
      savedChartsCount: savedChartsCount,
      maxSavedCharts: maxSavedCharts,
      hasUnlimitedSavedCharts: hasUnlimitedSavedCharts,
      hasDeepInterpretation: hasDeepInterpretation,
      hasPdfExport: hasPdfExport,
      hasPriorityServer: hasPriorityServer,
      referralCode: referralCode,
    );
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    fullName: (json['fullName'] ?? json['displayName'] ?? '').toString(),
    displayName: json['displayName']?.toString(),
    phone: json['phone']?.toString(),
    birthDate: (json['birthDate'] ?? json['dateOfBirth'])?.toString(),
    birthTime: (json['birthTime'] ?? json['timeOfBirth'] ?? json['solarTime'])
        ?.toString(),
    gender: json['gender']?.toString(),
    memberSince:
        (json['createdAt'] ??
                json['created_at'] ??
                json['dateJoined'] ??
                json['date_joined'] ??
                json['joinedAt'] ??
                json['joined_at'] ??
                json['memberSince'])
            ?.toString(),
    coinBalance: (json['coinBalance'] as num?)?.toInt() ?? 0,
    isPremium: json['isPremium'] == true || json['is_premium'] == true,
    role: json['role']?.toString() ?? 'member',
    authProvider: json['authProvider']?.toString() ?? 'credentials',
    avatarUrl: json['avatarUrl']?.toString(),
    packageName: (json['packageName'] ?? json['package_name'])?.toString(),
    packageCode: (json['packageCode'] ?? json['package_code'])?.toString(),
    packageBadge: (json['packageBadge'] ?? json['package_badge'])?.toString(),
    premiumExpiryDate:
        (json['premiumExpiryDate'] ?? json['premium_expiry_date'])?.toString(),
    hasPassword: json['hasPassword'] == true || json['has_password'] == true,
    unlimitedCoins:
        json['unlimitedCoins'] == true || json['unlimited_coins'] == true,
    dailyAiQuestionsLeft:
        ((json['dailyAiQuestionsLeft'] ?? json['daily_ai_questions_left'])
                as num?)
            ?.toInt(),
    dailyQuestionsUsed:
        ((json['dailyQuestionsUsed'] ?? json['daily_questions_used']) as num?)
            ?.toInt(),
    aiDailyLimit: ((json['aiDailyLimit'] ?? json['ai_daily_limit']) as num?)
        ?.toInt(),
    maxAiQuestions:
        (json['maxAiQuestions'] as num?)?.toInt() ??
        ((json['aiDailyLimit'] ?? json['ai_daily_limit']) as num?)?.toInt(),
    hasUnlimitedAi:
        json['hasUnlimitedAi'] == true || json['has_unlimited_ai'] == true,
    hasAiChatHistory:
        json['hasAiChatHistory'] == true || json['has_ai_chat_history'] == true,
    savedChartsCount: (json['savedChartsCount'] as num?)?.toInt(),
    maxSavedCharts: (json['maxSavedCharts'] as num?)?.toInt(),
    hasUnlimitedSavedCharts:
        json['hasUnlimitedSavedCharts'] == true ||
        json['has_unlimited_saved_charts'] == true,
    hasDeepInterpretation:
        json['hasDeepInterpretation'] == true ||
        json['has_deep_interpretation'] == true,
    hasPdfExport:
        json['hasPdfExport'] == true || json['has_pdf_export'] == true,
    hasPriorityServer:
        json['hasPriorityServer'] == true ||
        json['has_priority_server'] == true,
    referralCode: json['referralCode']?.toString(),
  );
}

class AuthSession {
  const AuthSession({required this.token, required this.user});
  final String token;
  final AuthUser user;
}
