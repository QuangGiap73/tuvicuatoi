import 'package:flutter_riverpod/flutter_riverpod.dart';

/// `true` khi người dùng đang xem một màn của ví. `WalletController` chỉ đồng
/// bộ định kỳ trong lúc này, để không gọi mạng khi đang ở tab khác.
class WalletRouteActivityController extends Notifier<bool> {
  @override
  bool build() => false;

  void setActive(bool value) {
    if (state != value) state = value;
  }
}

final walletRouteActivityProvider =
    NotifierProvider<WalletRouteActivityController, bool>(
      WalletRouteActivityController.new,
    );
