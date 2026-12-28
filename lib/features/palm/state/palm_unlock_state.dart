import 'package:flutter/foundation.dart';

import '../domain/palm_billing.dart';
import '../domain/palm_coupon.dart';

enum PalmUnlockPhase {
  /// Đang lấy danh sách gói.
  loading,

  /// Có gói để chọn (kèm báo giá của gói đang chọn).
  ready,

  /// Đang trừ Xu; khoá mọi thao tác.
  paying,

  /// Đã mở khóa xong.
  done,

  /// Không lấy được gói.
  failed,
}

@immutable
class PalmUnlockState {
  const PalmUnlockState({
    this.phase = PalmUnlockPhase.loading,
    this.products = const [],
    this.selectedSku,
    this.quote,
    this.quoting = false,
    this.message,
    this.couponCode,
    this.couponBusy = false,
    this.couponMessage,
    this.vouchers = const [],
  });

  final PalmUnlockPhase phase;
  final List<PalmProduct> products;
  final String? selectedSku;

  /// Báo giá của [selectedSku]; null khi chưa có hoặc đang lấy lại.
  final PalmCoinQuote? quote;
  final bool quoting;

  /// Lỗi/ghi chú gần nhất để hiện trong bảng.
  final String? message;

  /// Mã ưu đãi đang áp (máy chủ đã xác nhận giảm giá), `null` nếu chưa áp.
  final String? couponCode;

  /// Đang hỏi máy chủ về một mã vừa nhập.
  final bool couponBusy;

  /// Lý do mã vừa nhập không dùng được (hiện ngay dưới ô nhập mã).
  final String? couponMessage;

  /// Mã gợi ý của tài khoản (có thể rỗng; lấy lỗi thì bỏ qua).
  final List<PalmVoucher> vouchers;

  PalmProduct? get selected {
    for (final p in products) {
      if (p.skuCode == selectedSku) return p;
    }
    return null;
  }

  bool get canPay =>
      phase == PalmUnlockPhase.ready &&
      !quoting &&
      !couponBusy &&
      quote != null &&
      quote!.canAfford;

  /// Có thể nhập hoặc đổi mã lúc này.
  bool get canEditCoupon =>
      phase == PalmUnlockPhase.ready &&
      !quoting &&
      !couponBusy &&
      selectedSku != null;

  PalmUnlockState copyWith({
    PalmUnlockPhase? phase,
    List<PalmProduct>? products,
    String? selectedSku,
    PalmCoinQuote? quote,
    bool clearQuote = false,
    bool? quoting,
    String? message,
    bool clearMessage = false,
    String? couponCode,
    bool clearCoupon = false,
    bool? couponBusy,
    String? couponMessage,
    bool clearCouponMessage = false,
    List<PalmVoucher>? vouchers,
  }) => PalmUnlockState(
    phase: phase ?? this.phase,
    products: products ?? this.products,
    selectedSku: selectedSku ?? this.selectedSku,
    quote: clearQuote ? null : quote ?? this.quote,
    quoting: quoting ?? this.quoting,
    message: clearMessage ? null : message ?? this.message,
    couponCode: clearCoupon ? null : couponCode ?? this.couponCode,
    couponBusy: couponBusy ?? this.couponBusy,
    couponMessage: clearCouponMessage
        ? null
        : couponMessage ?? this.couponMessage,
    vouchers: vouchers ?? this.vouchers,
  );
}
