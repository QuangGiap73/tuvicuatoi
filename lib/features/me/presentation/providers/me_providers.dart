import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../wallet/presentation/wallet_controller.dart';
import '../../domain/me_profile.dart';

/// Hồ sơ rút gọn của người dùng đang đăng nhập; null = khách. Chỉ báo đổi khi
/// một trường hiển thị đổi (record so sánh theo giá trị).
final meProfileProvider = Provider<MeProfile?>((ref) {
  final user = ref.watch(
    authControllerProvider.select((state) => state.asData?.value?.user),
  );
  return user == null ? null : meProfileOf(user);
});

/// Số dư Xu hiển thị: ưu tiên số mới nhất từ ví (đồng bộ sau mỗi giao dịch),
/// chưa có thì dùng số lưu trong phiên đăng nhập.
final meBalanceProvider = Provider<int?>((ref) {
  final fromWallet = ref.watch(
    walletControllerProvider.select((state) => state.info?.balance),
  );
  if (fromWallet != null) return fromWallet;
  return ref.watch(
    authControllerProvider.select(
      (state) => state.asData?.value?.user.coinBalance,
    ),
  );
});

/// Tài khoản có Xu không giới hạn (không hiện số dư cụ thể).
final meUnlimitedCoinsProvider = Provider<bool>(
  (ref) => ref.watch(
    authControllerProvider.select(
      (state) => state.asData?.value?.user.unlimitedCoins ?? false,
    ),
  ),
);
