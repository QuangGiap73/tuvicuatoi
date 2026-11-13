import 'package:in_app_purchase/in_app_purchase.dart';

enum GooglePlayPurchaseStage {
  disabled,
  loading,
  ready,
  purchasing,
  pending,
  verifying,
  success,
  failed,
}

class GooglePlayBillingState {
  const GooglePlayBillingState({
    this.stage = GooglePlayPurchaseStage.disabled,
    this.products = const {},
    this.processingProductId,
    this.message,
  });

  final GooglePlayPurchaseStage stage;
  final Map<String, ProductDetails> products;
  final String? processingProductId;
  final String? message;

  bool get isEnabled => stage != GooglePlayPurchaseStage.disabled;

  GooglePlayBillingState copyWith({
    GooglePlayPurchaseStage? stage,
    Map<String, ProductDetails>? products,
    String? processingProductId,
    String? message,
    bool clearProcessingProduct = false,
    bool clearMessage = false,
  }) => GooglePlayBillingState(
    stage: stage ?? this.stage,
    products: products ?? this.products,
    processingProductId: clearProcessingProduct
        ? null
        : processingProductId ?? this.processingProductId,
    message: clearMessage ? null : message ?? this.message,
  );
}
