import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/wallet_repository.dart';
import '../../domain/payment_order_view.dart';
import '../../domain/wallet_models.dart';
import '../controllers/payment_order_controller.dart';
import '../state/payment_order_state.dart';

final paymentOrdersControllerProvider =
    NotifierProvider<PaymentOrdersController, PaymentOrdersState>(
      PaymentOrdersController.new,
    );

final paymentOrderDetailProvider = FutureProvider.autoDispose
    .family<PaymentOrder, String>((ref, orderId) async {
      ref.watch(authSessionUserIdProvider);
      final token = CancelToken();
      ref.onDispose(() => token.cancel('Màn hình chi tiết đơn đã đóng'));
      return ref
          .read(walletRepositoryProvider)
          .getOrder(orderId: orderId, cancelToken: token);
    });

enum PaymentOrdersStage { loading, failed, empty, data }

typedef PaymentOrdersStatus = ({PaymentOrdersStage stage, String? error});

/// Trạng thái chung của vùng danh sách đơn (đang tải / lỗi / rỗng / có đơn).
final paymentOrdersStatusProvider = Provider.autoDispose<PaymentOrdersStatus>(
  (ref) => ref.watch(
    paymentOrdersControllerProvider.select((s) {
      if (s.orders.isNotEmpty) {
        return (stage: PaymentOrdersStage.data, error: null);
      }
      if (s.isLoading) return (stage: PaymentOrdersStage.loading, error: null);
      if (s.error != null) {
        return (stage: PaymentOrdersStage.failed, error: s.error);
      }
      // Chưa gọi lần nào cũng coi là đang tải (trang sẽ gọi ngay khi mở).
      if (s.fetchedAt == null) {
        return (stage: PaymentOrdersStage.loading, error: null);
      }
      return (stage: PaymentOrdersStage.empty, error: null);
    }),
  ),
);

/// Các dòng đã chuẩn bị sẵn; chỉ tính lại khi danh sách đơn đổi.
final paymentOrderRowsProvider = Provider.autoDispose<List<PaymentOrderRow>>((
  ref,
) {
  final orders = ref.watch(
    paymentOrdersControllerProvider.select((s) => s.orders),
  );
  return List.unmodifiable(orders.map(PaymentOrderRow.of));
});
