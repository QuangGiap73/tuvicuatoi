import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://tuvicuatoi.com/api',
  );

  /// Địa chỉ trang web, dùng để tạo liên kết chia sẻ bài viết.
  static const siteUrl = String.fromEnvironment(
    'SITE_URL',
    defaultValue: 'https://tuvicuatoi.com',
  );

  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '179234634841-fiuap15pqqvrq3nji0qckh3h8fuhvoi3.apps.googleusercontent.com',
  );

  static const googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
    defaultValue:
        '179234634841-ra3k7v7v5flj5mplro94q8b54prrrd3o.apps.googleusercontent.com',
  );

  /// Luôn hiện onboarding mỗi lần mở app, kể cả khi đã xem hoặc đã đăng nhập,
  /// để kiểm tra giao diện. Mặc định chỉ bật ở build debug; build release luôn
  /// tắt. Ép tắt khi chạy debug: `--dart-define=ONBOARDING_ALWAYS=false`.
  static const alwaysShowOnboarding = bool.fromEnvironment(
    'ONBOARDING_ALWAYS',
    defaultValue: kDebugMode,
  );

  /// Store builds use Google Play Billing for all digital purchases. It can
  /// still be disabled explicitly for local UI-only development builds.
  static const googlePlayBillingEnabled = bool.fromEnvironment(
    'GOOGLE_PLAY_BILLING_ENABLED',
    defaultValue: true,
  );

  /// StoreKit purchases are enabled by default on iOS because TestFlight and
  /// development-signed builds both use Apple's sandbox environment.
  static const appStoreBillingEnabled = bool.fromEnvironment(
    'APP_STORE_BILLING_ENABLED',
    defaultValue: true,
  );

  static bool get storeBillingEnabled => switch (defaultTargetPlatform) {
    TargetPlatform.android => googlePlayBillingEnabled,
    TargetPlatform.iOS => appStoreBillingEnabled,
    _ => false,
  };
}
