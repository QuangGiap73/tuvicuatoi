import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../../../core/config/app_config.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/google_play_billing_service.dart';
import '../../data/wallet_repository.dart';
import '../../domain/google_play_products.dart';
import '../wallet_controller.dart';
import '../state/google_play_billing_state.dart';

final googlePlayBillingServiceProvider = Provider<GooglePlayBillingService>(
  (_) => GooglePlayBillingService(),
);

class GooglePlayBillingController extends Notifier<GooglePlayBillingState> {
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  final Set<String> _processingTokens = {};

  @override
  GooglePlayBillingState build() {
    if (!AppConfig.storeBillingEnabled) {
      return const GooglePlayBillingState();
    }
    final service = ref.read(googlePlayBillingServiceProvider);
    _purchaseSubscription = service.purchases.listen(
      _onPurchases,
      onError: (Object error, StackTrace stackTrace) {
        state = state.copyWith(
          stage: GooglePlayPurchaseStage.failed,
          message: 'Không thể theo dõi giao dịch cửa hàng: $error',
          clearProcessingProduct: true,
        );
      },
    );
    ref.onDispose(() {
      unawaited(_purchaseSubscription?.cancel());
    });
    Future.microtask(initialize);
    return const GooglePlayBillingState(stage: GooglePlayPurchaseStage.loading);
  }

  Future<void> initialize() async {
    if (!AppConfig.storeBillingEnabled) return;
    state = state.copyWith(
      stage: GooglePlayPurchaseStage.loading,
      clearMessage: true,
    );
    final service = ref.read(googlePlayBillingServiceProvider);
    try {
      if (!await service.isAvailable()) {
        state = state.copyWith(
          stage: GooglePlayPurchaseStage.failed,
          message: 'Thanh toán trong ứng dụng chưa khả dụng trên thiết bị này.',
        );
        return;
      }
      final response = await service.loadProducts();
      if (response.error != null) {
        state = state.copyWith(
          stage: GooglePlayPurchaseStage.failed,
          message: response.error!.message,
        );
        return;
      }
      final products = {
        for (final item in response.productDetails) item.id: item,
      };
      state = state.copyWith(
        stage: GooglePlayPurchaseStage.ready,
        products: Map.unmodifiable(products),
        message: response.notFoundIDs.isEmpty
            ? null
            : 'Một số gói chưa được kích hoạt trên cửa hàng ứng dụng.',
        clearProcessingProduct: true,
        clearMessage: response.notFoundIDs.isEmpty,
      );
    } catch (error) {
      state = state.copyWith(
        stage: GooglePlayPurchaseStage.failed,
        message: 'Không thể tải sản phẩm từ cửa hàng ứng dụng: $error',
      );
    }
  }

  Future<void> purchase(String productId) async {
    final product = state.products[productId];
    if (product == null || state.stage == GooglePlayPurchaseStage.purchasing) {
      return;
    }
    state = state.copyWith(
      stage: GooglePlayPurchaseStage.purchasing,
      processingProductId: productId,
      clearMessage: true,
    );
    try {
      final service = ref.read(googlePlayBillingServiceProvider);
      final started = GooglePlayProducts.isMembership(productId)
          ? await service.buyMembership(product)
          : await service.buyCoinProduct(product);
      if (!started) {
        state = state.copyWith(
          stage: GooglePlayPurchaseStage.ready,
          message: 'Cửa hàng ứng dụng chưa thể bắt đầu giao dịch.',
          clearProcessingProduct: true,
        );
      }
    } catch (error) {
      state = state.copyWith(
        stage: GooglePlayPurchaseStage.failed,
        message: 'Không thể bắt đầu thanh toán: $error',
        clearProcessingProduct: true,
      );
    }
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          state = state.copyWith(
            stage: GooglePlayPurchaseStage.pending,
            processingProductId: purchase.productID,
            message: 'Giao dịch đang được cửa hàng xử lý.',
          );
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _verify(purchase);
        case PurchaseStatus.canceled:
          state = state.copyWith(
            stage: GooglePlayPurchaseStage.ready,
            message: 'Bạn đã hủy giao dịch.',
            clearProcessingProduct: true,
          );
        case PurchaseStatus.error:
          state = state.copyWith(
            stage: GooglePlayPurchaseStage.failed,
            message: purchase.error?.message ?? 'Thanh toán không thành công.',
            clearProcessingProduct: true,
          );
      }
    }
  }

  Future<void> _verify(PurchaseDetails purchase) async {
    final isApple = defaultTargetPlatform == TargetPlatform.iOS;
    final verificationKey = isApple
        ? (purchase.purchaseID ?? '').trim()
        : purchase.verificationData.serverVerificationData.trim();
    if (verificationKey.isEmpty || !_processingTokens.add(verificationKey)) {
      if (verificationKey.isEmpty) {
        state = state.copyWith(
          stage: GooglePlayPurchaseStage.failed,
          message: isApple
              ? 'App Store chưa trả về mã giao dịch để xác minh.'
              : 'Google Play chưa trả về purchase token để xác minh.',
          clearProcessingProduct: true,
        );
      }
      return;
    }
    state = state.copyWith(
      stage: GooglePlayPurchaseStage.verifying,
      processingProductId: purchase.productID,
      message: 'Đang xác minh giao dịch với máy chủ…',
    );
    try {
      final repository = ref.read(walletRepositoryProvider);
      final receipt = isApple
          ? await repository.verifyApplePurchase(
              productId: purchase.productID,
              transactionId: verificationKey,
            )
          : await repository.verifyGooglePlayPurchase(
              productId: purchase.productID,
              purchaseToken: verificationKey,
              orderId: purchase.purchaseID,
            );
      final balance = receipt.coinBalance;
      if (balance != null) {
        ref.read(authControllerProvider.notifier).applyCoinBalance(balance);
        ref.read(walletControllerProvider.notifier).applyBalance(balance);
      }
      if (GooglePlayProducts.isMembership(purchase.productID)) {
        final auth = ref.read(authControllerProvider.notifier);
        final packageCode =
            receipt.packageCode ??
            GooglePlayProducts.membershipCodeForProductId(purchase.productID);
        if (packageCode != null && packageCode.trim().isNotEmpty) {
          auth.applyMembership(
            packageCode: packageCode,
            expiryDate: receipt.expiryDate,
          );
        }
        try {
          await auth.refreshProfile();
        } catch (_) {
          // Verification already succeeded. A transient profile refresh must
          // not turn a paid purchase into a failed/unacknowledged transaction.
        }
        if (packageCode != null && packageCode.trim().isNotEmpty) {
          // Re-apply the backend-confirmed receipt in case /auth/me is briefly
          // stale while the subscription projection is being synchronized.
          auth.applyMembership(
            packageCode: packageCode,
            expiryDate: receipt.expiryDate,
          );
        }
      }
      await ref
          .read(googlePlayBillingServiceProvider)
          .complete(
            purchase,
            consumable: GooglePlayProducts.isCoin(purchase.productID),
          );
      state = state.copyWith(
        stage: GooglePlayPurchaseStage.success,
        message: receipt.alreadyProcessed
            ? 'Giao dịch đã được đồng bộ trước đó.'
            : GooglePlayProducts.isMembership(purchase.productID)
            ? 'Đã kích hoạt gói hội viên và tặng ${receipt.coinsGranted} Xu.'
            : 'Đã cộng ${receipt.coinsGranted} Xu vào tài khoản.',
        clearProcessingProduct: true,
      );
    } on WalletException catch (error) {
      state = state.copyWith(
        stage: GooglePlayPurchaseStage.failed,
        message: error.message,
        clearProcessingProduct: true,
      );
    } catch (error) {
      state = state.copyWith(
        stage: GooglePlayPurchaseStage.failed,
        message: 'Chưa thể xác minh giao dịch. Ứng dụng sẽ thử lại: $error',
        clearProcessingProduct: true,
      );
    } finally {
      _processingTokens.remove(verificationKey);
    }
  }
}
