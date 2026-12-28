import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/palm_repository.dart';
import '../../domain/palm_billing.dart';
import '../../domain/palm_coupon.dart';
import '../../domain/palm_error.dart';
import '../../domain/palm_reading.dart';
import '../../state/palm_unlock_state.dart';
import 'palm_history_provider.dart';
import 'palm_result_provider.dart';

/// Gói Ngự Thư (kèm PDF Hoàng Gia) chỉ bán khi app có tính năng xuất PDF (TC-07);
/// chưa có thì không bán để người dùng không trả tiền cho thứ chưa dùng được.
const palmPdfAvailable = false;

bool palmProductIsSellable(PalmProduct p) =>
    palmPdfAvailable || !p.includesRoyalPdf;

/// Mở khóa trọn bộ 16 hồi bằng Xu: lấy gói → báo giá → trừ Xu.
///
/// An toàn tiền bạc:
/// * Chỉ trừ Xu khi người dùng bấm xác nhận; tiền trừ đúng giá đã báo
///   (`expected_cost`), máy chủ từ chối nếu giá đã đổi.
/// * Mỗi lần chỉ một lệnh thanh toán chạy ([PalmUnlockPhase.paying]).
/// * Mất mạng giữa chừng: kiểm tra lại trạng thái mở khóa trước khi cho thử
///   lại, để không bao giờ trừ Xu hai lần cho một lần quét.
class PalmUnlockController extends Notifier<PalmUnlockState> {
  PalmUnlockController(this.scanId);

  final String scanId;
  CancelToken? _token;

  /// Tăng mỗi lần đổi gói/làm lại để bỏ qua báo giá đến muộn.
  int _generation = 0;

  /// Tăng mỗi lần tải lại bảng; mã gợi ý đến muộn của lần trước bị bỏ.
  int _loadId = 0;

  @override
  PalmUnlockState build() {
    ref.onDispose(() => _token?.cancel());
    Future.microtask(() {
      if (ref.mounted) load();
    });
    return const PalmUnlockState();
  }

  PalmRepository get _repo => ref.read(palmRepositoryProvider);

  Future<void> load() async {
    final generation = ++_generation;
    final loadId = ++_loadId;
    _token?.cancel();
    final token = _token = CancelToken();
    state = const PalmUnlockState();
    try {
      final all = await _repo.products(scanId, cancelToken: token);
      final products = all.where(palmProductIsSellable).toList();
      if (!ref.mounted || generation != _generation) return;
      if (products.isEmpty && !all.any((p) => p.isAlreadyUnlocked)) {
        state = state.copyWith(
          phase: PalmUnlockPhase.failed,
          message: PalmException.of(PalmErrorKind.server).message,
        );
        return;
      }
      if (all.any((p) => p.isAlreadyUnlocked)) {
        await _syncUnlocked();
        return;
      }
      state = state.copyWith(
        phase: PalmUnlockPhase.ready,
        products: products,
        selectedSku: products.first.skuCode,
      );
      unawaited(_loadVouchers(loadId));
      await _requote(generation);
    } on PalmException catch (error) {
      if (!ref.mounted || generation != _generation) return;
      if (error.kind == PalmErrorKind.cancelled) return;
      state = state.copyWith(
        phase: PalmUnlockPhase.failed,
        message: error.message,
      );
    }
  }

  /// Chọn gói khác và lấy báo giá của gói đó.
  Future<void> select(String skuCode) async {
    if (state.phase != PalmUnlockPhase.ready || skuCode == state.selectedSku) {
      return;
    }
    final generation = ++_generation;
    state = state.copyWith(
      selectedSku: skuCode,
      clearQuote: true,
      clearMessage: true,
      clearCouponMessage: true,
      couponBusy: false,
    );
    await _requote(generation);
  }

  Future<void> _requote(int generation, {bool keepMessage = false}) async {
    final sku = state.selectedSku;
    if (sku == null) return;
    state = state.copyWith(quoting: true, clearMessage: !keepMessage);
    try {
      final quote = await _repo.quote(
        scanId,
        sku,
        couponCode: state.couponCode,
        cancelToken: _token,
      );
      if (!ref.mounted || generation != _generation) return;
      if (quote.alreadyUnlocked) {
        await _syncUnlocked();
        return;
      }
      state = state.copyWith(quote: quote, quoting: false);
    } on PalmException catch (error) {
      if (!ref.mounted || generation != _generation) return;
      if (error.kind == PalmErrorKind.cancelled) return;
      if (error.kind == PalmErrorKind.invalidCoupon &&
          state.couponCode != null) {
        // Mã đang áp không còn dùng được (đổi gói, hết hạn...): bỏ mã và báo
        // giá lại giá gốc để người dùng không bao giờ thấy giá sai.
        state = state.copyWith(
          clearCoupon: true,
          couponMessage: error.message,
          clearQuote: true,
        );
        await _requote(generation, keepMessage: keepMessage);
        return;
      }
      state = state.copyWith(
        quoting: false,
        clearQuote: true,
        message: error.message,
      );
    }
  }

  /// Áp một mã ưu đãi: máy chủ báo giá lại kèm mã, app chỉ giữ mã khi máy
  /// chủ thật sự giảm giá. Mã sai không làm mất báo giá đang có.
  Future<void> applyCoupon(String raw) async {
    final code = normalizeCouponCode(raw);
    final sku = state.selectedSku;
    if (code.isEmpty || sku == null || !state.canEditCoupon) return;
    if (code == state.couponCode) return;
    final generation = ++_generation;
    state = state.copyWith(couponBusy: true, clearCouponMessage: true);
    try {
      final quote = await _repo.quote(
        scanId,
        sku,
        couponCode: code,
        cancelToken: _token,
      );
      if (!ref.mounted || generation != _generation) return;
      if (quote.alreadyUnlocked) {
        await _syncUnlocked();
        return;
      }
      if (quote.discountCoins <= 0) {
        state = state.copyWith(
          couponBusy: false,
          couponMessage: 'Mã này chưa giảm được giá cho gói đang chọn.',
        );
        return;
      }
      state = state.copyWith(couponBusy: false, couponCode: code, quote: quote);
    } on PalmException catch (error) {
      if (!ref.mounted || generation != _generation) return;
      if (error.kind == PalmErrorKind.cancelled) return;
      state = state.copyWith(couponBusy: false, couponMessage: error.message);
    }
  }

  /// Bỏ mã đang áp và báo giá lại giá gốc.
  Future<void> removeCoupon() async {
    if (state.couponCode == null || !state.canEditCoupon) return;
    final generation = ++_generation;
    state = state.copyWith(
      clearCoupon: true,
      clearCouponMessage: true,
      clearQuote: true,
    );
    await _requote(generation);
  }

  /// Mã gợi ý chỉ để tham khảo: lỗi thì bỏ qua, không chặn việc mở khóa.
  Future<void> _loadVouchers(int loadId) async {
    try {
      final all = await _repo.vouchers(cancelToken: _token);
      if (!ref.mounted || loadId != _loadId) return;
      final now = DateTime.now();
      state = state.copyWith(
        vouchers: [
          for (final v in all)
            if (v.code.isNotEmpty && !v.isExpired(now) && !v.isDreamOnly) v,
        ],
      );
    } on PalmException {
      // Không có gợi ý thì người dùng vẫn tự nhập mã được.
    }
  }

  /// Báo giá lại (nút "Thử lại" khi báo giá lỗi).
  Future<void> retryQuote() async {
    if (state.phase != PalmUnlockPhase.ready || state.quoting) return;
    await _requote(++_generation);
  }

  /// Trừ Xu theo đúng báo giá đang hiện.
  Future<void> pay() async {
    final quote = state.quote;
    final sku = state.selectedSku;
    if (!state.canPay || quote == null || sku == null) return;
    final generation = ++_generation;
    state = state.copyWith(phase: PalmUnlockPhase.paying, clearMessage: true);
    try {
      final result = await _repo.checkout(
        scanId,
        sku,
        expectedCost: quote.totalCoins,
        couponCode: state.couponCode,
      );
      if (!ref.mounted) return;
      if (!result.success && !result.isUnlockedFull) {
        throw PalmException.of(PalmErrorKind.server);
      }
      await _applyCheckout(result);
    } on PalmException catch (error) {
      if (!ref.mounted) return;
      await _afterPayFailure(error, generation);
    }
  }

  Future<void> _afterPayFailure(PalmException error, int generation) async {
    // Đã mở khóa từ trước (hoặc lần trả trước thực ra đã thành công).
    if (error.kind == PalmErrorKind.alreadyUnlocked) {
      await _syncUnlocked();
      return;
    }
    final uncertain =
        error.kind == PalmErrorKind.timeout ||
        error.kind == PalmErrorKind.offline;
    if (uncertain && await _isUnlockedOnServer()) {
      await _syncUnlocked();
      return;
    }
    if (!ref.mounted) return;
    state = state.copyWith(
      phase: PalmUnlockPhase.ready,
      message: uncertain
          ? 'Chưa nhận được xác nhận từ máy chủ. Hãy kiểm tra lại số dư '
                'trước khi thử lại.'
          : error.message,
    );
    // Giá hoặc số dư có thể đã đổi: lấy báo giá mới.
    await _requote(generation, keepMessage: true);
  }

  Future<bool> _isUnlockedOnServer() async {
    try {
      final products = await _repo.products(scanId);
      return products.any((p) => p.isAlreadyUnlocked);
    } on PalmException {
      return false;
    }
  }

  Future<void> _applyCheckout(PalmCheckout result) async {
    ref.read(authControllerProvider.notifier).applyCoinBalance(result.balance);
    // Dùng luôn bài luận giải máy chủ trả kèm; thiếu hoặc còn khóa thì tải lại.
    final reading = result.reading;
    final usable =
        reading != null && (reading.isUnlockedFull || !result.isUnlockedFull);
    await _finish(reading: usable ? reading : null);
  }

  /// Máy chủ báo đã mở khóa: lấy lại kết quả đầy đủ rồi đóng.
  Future<void> _syncUnlocked() => _finish();

  Future<void> _finish({PalmReading? reading}) async {
    final result = ref.read(palmResultProvider(scanId).notifier);
    final fresh = reading;
    var synced = true;
    if (fresh != null) {
      result.applyReading(fresh);
    } else {
      synced = await result.reload();
    }
    if (!ref.mounted) return;
    // Nhãn "Mở đủ 16 hồi" ở lịch sử cũng phải cập nhật.
    ref.read(palmHistoryProvider.notifier).load();
    state = state.copyWith(
      phase: PalmUnlockPhase.done,
      message: synced
          ? null
          : 'Đã mở khóa thành công nhưng chưa tải lại được nội dung. '
                'Hãy kéo để tải lại hoặc mở lại kết quả.',
      clearMessage: synced,
    );
  }
}

final palmUnlockProvider = NotifierProvider.autoDispose
    .family<PalmUnlockController, PalmUnlockState, String>(
      PalmUnlockController.new,
      retry: (_, _) => null,
    );
