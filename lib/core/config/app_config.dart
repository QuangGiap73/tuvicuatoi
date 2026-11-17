import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://tuvicuatoi.com/api',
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

  /// Enable only for a Play-distributed build whose backend verifies tokens.
  /// Release builds opt in explicitly with
  /// --dart-define=GOOGLE_PLAY_BILLING_ENABLED=true.
  static const googlePlayBillingEnabled = bool.fromEnvironment(
    'GOOGLE_PLAY_BILLING_ENABLED',
    defaultValue: false,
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

  /// PayOS/VietQR top-up is temporarily disabled.
  /// Enable explicitly when the QR checkout flow is ready again.
  static const payOsCheckoutEnabled = bool.fromEnvironment(
    'PAYOS_CHECKOUT_ENABLED',
    defaultValue: false,
  );
}
