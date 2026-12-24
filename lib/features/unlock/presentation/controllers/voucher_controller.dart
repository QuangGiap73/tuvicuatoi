import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/voucher_repository.dart';
import '../../domain/unlock_request.dart';
import '../../domain/voucher_quote.dart';

enum VoucherStatus { idle, checking, applied, failed }

class VoucherState {
  const VoucherState({
    this.status = VoucherStatus.idle,
    this.quote,
    this.message,
  });

  final VoucherStatus status;

  /// Có khi [status] là `applied`.
  final VoucherQuote? quote;

  /// Lời báo lỗi khi [status] là `failed`.
  final String? message;

  /// Số Xu được giảm (0 nếu chưa áp mã).
  int get discount =>
      status == VoucherStatus.applied ? quote!.discountCoins : 0;
}

/// Mã ưu đãi của bảng xác nhận đang mở. Tự huỷ khi bảng đóng
/// (`autoDispose`), nên lần mở sau luôn bắt đầu sạch.
class VoucherController extends Notifier<VoucherState> {
  CancelToken? _token;
  int _session = 0;

  @override
  VoucherState build() {
    ref.onDispose(() => _token?.cancel('Đóng bảng xác nhận'));
    return const VoucherState();
  }

  Future<void> apply(String code, UnlockRequest request) async {
    final value = code.trim();
    if (value.isEmpty || state.status == VoucherStatus.checking) return;
    _token?.cancel('Kiểm tra mã khác');
    final token = _token = CancelToken();
    final session = ++_session;
    state = const VoucherState(status: VoucherStatus.checking);
    try {
      final quote = await ref
          .read(voucherRepositoryProvider)
          .validate(
            code: value,
            featureKey: request.featureKey,
            originalCost: request.originalCost,
            cancelToken: token,
          );
      if (session != _session) return;
      state = VoucherState(
        status: VoucherStatus.applied,
        quote: VoucherQuote(
          code: quote.code.isEmpty ? value.toUpperCase() : quote.code,
          discountCoins: quote.discountCoins,
          finalCost: quote.finalCost,
          message: quote.message,
        ),
      );
    } on VoucherException catch (error) {
      if (session != _session) return;
      state = VoucherState(
        status: VoucherStatus.failed,
        message: error.message,
      );
    } on DioException {
      // Chỉ còn trường hợp bị huỷ: đã có lần kiểm tra mới thay thế.
    } catch (_) {
      if (session != _session) return;
      state = const VoucherState(
        status: VoucherStatus.failed,
        message: 'Không thể kiểm tra mã ưu đãi.',
      );
    }
  }

  void clear() {
    _token?.cancel('Bỏ mã ưu đãi');
    _session++;
    state = const VoucherState();
  }
}

final unlockVoucherProvider =
    NotifierProvider.autoDispose<VoucherController, VoucherState>(
      VoucherController.new,
    );
