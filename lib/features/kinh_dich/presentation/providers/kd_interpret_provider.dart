import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/kinh_dich_repository.dart';
import '../../domain/kd_error.dart';
import '../../domain/kd_interpretation.dart';
import '../../state/kd_interpret_state.dart';
import 'kd_entitlement_provider.dart';
import 'kd_result_provider.dart';

/// Luận giải AI của lá quẻ đang xem. **Trừ Xu / lượt thật** nên:
/// * chỉ chạy khi đã đăng nhập, có đủ tham số gieo, câu hỏi hợp lệ, và quyền
///   lợi đã biết là đủ trả;
/// * mỗi lúc chỉ một yêu cầu chạy, gọi lặp bị bỏ qua;
/// * mất mạng giữa chừng thì **không tự thử lại**: đọc lại số dư để người dùng
///   tự quyết (tránh trừ hai lần).
class KdInterpretController extends Notifier<KdInterpretState> {
  @override
  KdInterpretState build() {
    // Mở lá quẻ khác thì luận giải làm lại từ đầu; lá quẻ mở từ sổ kèm bài
    // luận có sẵn thì hiện luôn.
    final result = ref.watch(kdResultProvider.select((r) => r?.serial));
    final existing = ref.read(kdResultProvider)?.interpretation ?? '';
    if (result != null && existing.trim().isNotEmpty) {
      return KdInterpretState(phase: KdInterpretPhase.done, text: existing);
    }
    return const KdInterpretState();
  }

  /// Điều kiện đủ để gửi yêu cầu (không kiểm tra quyền lợi).
  bool get canStart {
    final result = ref.read(kdResultProvider);
    return result != null &&
        result.request != null &&
        kdIsValidQuestion(result.question) &&
        ref.read(authSessionUserIdProvider) != null &&
        !state.running;
  }

  Future<void> run() async {
    final result = ref.read(kdResultProvider);
    final entitlement = ref.read(kdEntitlementProvider).entitlement;
    if (!canStart ||
        result == null ||
        entitlement == null ||
        !entitlement.authenticated ||
        !entitlement.canAffordNext) {
      return;
    }
    final serial = result.serial;
    state = const KdInterpretState(phase: KdInterpretPhase.running);
    try {
      final reply = await ref
          .read(kinhDichRepositoryProvider)
          .interpret(
            KdInterpretRequest(
              cast: result.request!,
              question: result.question,
              domain: result.domain,
            ),
          );
      if (!ref.mounted) return;
      if (ref.read(kdResultProvider)?.serial != serial) return;
      if (reply.billing.authenticated) {
        ref.read(kdEntitlementProvider.notifier).apply(reply.billing);
      }
      if (reply.isEmpty) {
        // Máy chủ trả rỗng: coi như lỗi, để máy chủ tự hoàn (nếu có) và người
        // dùng xem lại số dư.
        state = KdInterpretState(
          phase: KdInterpretPhase.failed,
          error: KdException.of(KdErrorKind.server),
          uncertain: true,
        );
        _refreshEntitlement();
        return;
      }
      state = KdInterpretState(
        phase: KdInterpretPhase.done,
        text: reply.text,
        domainLabel: reply.domainLabel.isNotEmpty
            ? reply.domainLabel
            : result.domain.label,
        coinCost: reply.coinCost,
        chargeSource: reply.chargeSource,
      );
    } on KdException catch (e) {
      if (!ref.mounted) return;
      if (ref.read(kdResultProvider)?.serial != serial) return;
      final uncertain =
          e.kind == KdErrorKind.timeout ||
          e.kind == KdErrorKind.offline ||
          e.kind == KdErrorKind.unknown;
      state = KdInterpretState(
        phase: KdInterpretPhase.failed,
        error: e,
        uncertain: uncertain,
      );
      // Số dư có thể đã đổi (trừ rồi hoàn, hoặc chưa trừ): đọc lại.
      _refreshEntitlement();
    }
  }

  void _refreshEntitlement() {
    ref.read(kdEntitlementProvider.notifier).refresh();
  }

  /// Bỏ thông báo lỗi để quay về trạng thái chọn.
  void dismissFailure() {
    if (state.phase == KdInterpretPhase.failed) {
      state = const KdInterpretState();
    }
  }
}

final kdInterpretProvider =
    NotifierProvider<KdInterpretController, KdInterpretState>(
      KdInterpretController.new,
    );
