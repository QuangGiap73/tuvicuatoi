import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/google_play_products.dart';
import '../../domain/package_view.dart';
import 'google_play_billing_providers.dart';
import 'top_up_providers.dart';

/// Thanh toán qua cửa hàng ứng dụng có bật trên nền tảng này không (ghi đè
/// được trong test).
final storeBillingEnabledProvider = Provider<bool>(
  (_) => AppConfig.storeBillingEnabled,
);

enum PackagesStage { loading, failed, ready }

/// Tải lần đầu thì quay vòng, lỗi mà chưa có dữ liệu thì báo lỗi; còn lại là
/// hiện dữ liệu đang có (kể cả khi đang tải lại nền).
final packagesStatusProvider = Provider<({PackagesStage stage, String? error})>(
  (ref) {
    final loading = ref.watch(topUpLoadingProvider);
    final error = ref.watch(topUpErrorProvider);
    final hasData =
        ref.watch(coinPackagesProvider).isNotEmpty ||
        ref.watch(membershipPackagesProvider).isNotEmpty;
    if (hasData) return (stage: PackagesStage.ready, error: null);
    if (loading) return (stage: PackagesStage.loading, error: null);
    if (error != null) return (stage: PackagesStage.failed, error: error);
    return (stage: PackagesStage.ready, error: null);
  },
);

final coinPackageViewsProvider = Provider<List<CoinPackageView>>(
  (ref) => CoinPackageView.of(ref.watch(coinPackagesProvider)),
);

final membershipCatalogProvider = Provider<MembershipCatalog>(
  (ref) => MembershipCatalog.of(ref.watch(membershipPackagesProvider)),
);

/// Trạng thái mua của một sản phẩm cửa hàng; mỗi thẻ chỉ dựng lại khi giá
/// hoặc trạng thái bận của chính sản phẩm đó đổi.
final packagePurchaseProvider = Provider.family<PackagePurchase, String?>((
  ref,
  productId,
) {
  final enabled = ref.watch(storeBillingEnabledProvider);
  if (!enabled || productId == null) return const PackagePurchase();
  final product = ref.watch(googlePlayProductProvider(productId));
  final busy = ref.watch(googlePlayProductBusyProvider(productId));
  return PackagePurchase(
    storePrice: product?.price,
    busy: busy,
    available: product != null,
  );
});

/// Gói hội viên (theo mã sản phẩm) có phải gói người dùng đang dùng không.
final isCurrentMembershipProvider = Provider.family<bool, String?>((
  ref,
  productId,
) {
  if (productId == null) return false;
  final current = ref.watch(
    authControllerProvider.select((value) {
      final user = value.asData?.value?.user;
      return GooglePlayProducts.membershipIdForCode(
        user?.packageCode ?? user?.packageName ?? '',
      );
    }),
  );
  return current == productId;
});

/// Số dư để hiện ở góc phải thanh tiêu đề; `null` khi chưa đăng nhập.
final packagesBalanceProvider = Provider<int?>(
  (ref) => ref.watch(
    authControllerProvider.select(
      (value) => value.asData?.value?.user.coinBalance,
    ),
  ),
);
