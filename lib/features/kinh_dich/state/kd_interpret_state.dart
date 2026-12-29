import 'package:flutter/foundation.dart';

import '../domain/kd_entitlement.dart';
import '../domain/kd_error.dart';

enum KdInterpretPhase {
  /// Chưa luận giải (hoặc đang chọn).
  idle,

  /// Đã gửi yêu cầu, chờ AI. Không được rời màn hình hay gửi lại.
  running,

  /// Có bài luận giải.
  done,

  /// Lần gần nhất thất bại.
  failed,
}

/// Trạng thái luận giải AI của lá quẻ đang xem.
@immutable
class KdInterpretState {
  const KdInterpretState({
    this.phase = KdInterpretPhase.idle,
    this.text = '',
    this.domainLabel = '',
    this.coinCost = 0,
    this.chargeSource = KdChargeSource.unknown,
    this.error,
    this.uncertain = false,
  });

  final KdInterpretPhase phase;

  /// Bài luận giải (khi [phase] là `done`).
  final String text;
  final String domainLabel;

  /// Xu đã trừ cho lần này (0 nếu dùng lượt combo / miễn phí).
  final int coinCost;
  final KdChargeSource chargeSource;
  final KdException? error;

  /// Mất mạng giữa chừng: chưa biết máy chủ đã trừ Xu hay chưa. Người dùng cần
  /// xem lại số dư trước khi bấm thử lại.
  final bool uncertain;

  bool get running => phase == KdInterpretPhase.running;
  bool get hasText => phase == KdInterpretPhase.done && text.trim().isNotEmpty;
}
