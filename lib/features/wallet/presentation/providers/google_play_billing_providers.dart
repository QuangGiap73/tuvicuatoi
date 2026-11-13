import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/google_play_billing_controller.dart';
import '../state/google_play_billing_state.dart';

final googlePlayBillingControllerProvider =
    NotifierProvider<GooglePlayBillingController, GooglePlayBillingState>(
      GooglePlayBillingController.new,
    );

final googlePlayProductProvider = Provider.family((ref, String productId) {
  return ref.watch(
    googlePlayBillingControllerProvider.select(
      (state) => state.products[productId],
    ),
  );
});

final googlePlayProductBusyProvider = Provider.family((ref, String productId) {
  return ref.watch(
    googlePlayBillingControllerProvider.select(
      (state) => state.processingProductId == productId,
    ),
  );
});
