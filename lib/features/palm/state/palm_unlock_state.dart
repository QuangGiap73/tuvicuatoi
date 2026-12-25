import 'package:flutter/foundation.dart';

import '../domain/palm_billing.dart';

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
  });

  final PalmUnlockPhase phase;
  final List<PalmProduct> products;
  final String? selectedSku;

  /// Báo giá của [selectedSku]; null khi chưa có hoặc đang lấy lại.
  final PalmCoinQuote? quote;
  final bool quoting;

  /// Lỗi/ghi chú gần nhất để hiện trong bảng.
  final String? message;

  PalmProduct? get selected {
    for (final p in products) {
      if (p.skuCode == selectedSku) return p;
    }
    return null;
  }

  bool get canPay =>
      phase == PalmUnlockPhase.ready &&
      !quoting &&
      quote != null &&
      quote!.canAfford;

  PalmUnlockState copyWith({
    PalmUnlockPhase? phase,
    List<PalmProduct>? products,
    String? selectedSku,
    PalmCoinQuote? quote,
    bool clearQuote = false,
    bool? quoting,
    String? message,
    bool clearMessage = false,
  }) => PalmUnlockState(
    phase: phase ?? this.phase,
    products: products ?? this.products,
    selectedSku: selectedSku ?? this.selectedSku,
    quote: clearQuote ? null : quote ?? this.quote,
    quoting: quoting ?? this.quoting,
    message: clearMessage ? null : message ?? this.message,
  );
}
