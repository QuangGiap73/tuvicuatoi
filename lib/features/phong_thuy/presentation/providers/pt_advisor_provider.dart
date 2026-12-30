import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/phong_thuy_repository.dart';
import '../../domain/pt_error.dart';
import '../../domain/pt_loan_dau.dart';
import '../../domain/pt_request.dart';
import '../../state/pt_advisor_state.dart';
import '../../state/pt_rooms_state.dart';
import 'pt_account_scope.dart';
import 'pt_analysis_provider.dart';
import 'pt_entitlement_provider.dart';
import 'pt_hub_provider.dart';
import 'pt_loan_dau_provider.dart';
import 'pt_rooms_provider.dart';

/// Loại nhà và ghi chú đang nhập ở phần Tư Vấn.
class PtAdvisorFormController extends Notifier<PtAdvisorForm> {
  @override
  PtAdvisorForm build() {
    ref.watch(ptAccountScopeProvider);
    return const PtAdvisorForm();
  }

  void setPropertyType(PtPropertyType type) {
    if (type != state.propertyType) state = state.copyWith(propertyType: type);
  }

  void setFocus(String text) {
    final value = text.length > PtAdviseRequest.maxFocusLength
        ? text.substring(0, PtAdviseRequest.maxFocusLength)
        : text;
    if (value != state.focus) state = state.copyWith(focus: value);
  }
}

final ptAdvisorFormProvider =
    NotifierProvider<PtAdvisorFormController, PtAdvisorForm>(
      PtAdvisorFormController.new,
    );

/// Số liệu ngôi nhà sẽ gửi đi tư vấn (chưa kèm ghi chú): hướng nhà, hồ sơ, lỗi
/// đã tích, phòng đã chốt và loại nhà.
final ptAdviseHouseProvider = Provider<PtAdviseRequest>((ref) {
  final facing = ref.watch(ptMeasureProvider.select((s) => s.facingDeg));
  final analysis = ref
      .watch(ptProfileProvider)
      .toRequest(
        facing,
        issueCodes: ptLoanDauOrdered(ref.watch(ptLoanDauProvider)),
      );
  return PtAdviseRequest(
    analysis: analysis,
    propertyType: ref.watch(
      ptAdvisorFormProvider.select((s) => s.propertyType),
    ),
    measuredRooms: PtRoomsState.measurementsOf(
      ref.watch(ptRoomsProvider.select((s) => s.locked)),
    ),
  );
});

/// Xin tư vấn AI. **Trừ Xu / lượt thật** nên:
/// * chỉ chạy khi đã đăng nhập và quyền lợi đã biết là đủ trả;
/// * mỗi lúc chỉ một yêu cầu, bấm lặp bị bỏ qua;
/// * mất mạng giữa chừng thì **không tự gửi lại**, chỉ đọc lại số dư;
/// * bài đã nhận được giữ cho tới khi có bài mới hoặc đổi tài khoản.
class PtAdviceController extends Notifier<PtAdviceState> {
  int _generation = 0;

  @override
  PtAdviceState build() {
    ref.watch(ptAccountScopeProvider);
    _generation++;
    return const PtAdviceState();
  }

  Future<void> submit() async {
    final wallet = ref.read(ptEntitlementProvider);
    final entitlement = wallet.entitlement;
    if (state.running ||
        wallet.purchasing ||
        ref.read(authSessionUserIdProvider) == null ||
        entitlement == null ||
        !entitlement.authenticated ||
        !entitlement.canAffordNext) {
      return;
    }
    final house = ref.read(ptAdviseHouseProvider);
    final request = PtAdviseRequest(
      analysis: house.analysis,
      propertyType: house.propertyType,
      measuredRooms: house.measuredRooms,
      userFocus: ref.read(ptAdvisorFormProvider).focus,
    );
    final generation = ++_generation;
    final previous = state;
    state = PtAdviceState(
      phase: PtAdvicePhase.running,
      advice: previous.advice,
      request: previous.request,
    );

    PtAdviceState failed(PtException error) => PtAdviceState(
      phase: PtAdvicePhase.failed,
      advice: previous.advice,
      request: previous.request,
      error: error,
      uncertain: ptMayHaveCharged(error),
    );

    try {
      final advice = await ref
          .read(phongThuyRepositoryProvider)
          .advise(request);
      if (!ref.mounted || generation != _generation) return;
      ref.read(ptEntitlementProvider.notifier).settle(advice.billing);
      state = advice.sections.isEmpty
          // Máy chủ trả bài rỗng: coi như lỗi để người dùng xem lại số dư.
          ? failed(PtException.of(PtErrorKind.server))
          : PtAdviceState(advice: advice, request: request);
    } on PtException catch (e) {
      if (!ref.mounted || generation != _generation) return;
      state = failed(e);
      // Số dư có thể đã đổi (trừ rồi hoàn, hoặc chưa trừ): đọc lại.
      ref.read(ptEntitlementProvider.notifier).refresh();
    }
  }
}

final ptAdviceProvider = NotifierProvider<PtAdviceController, PtAdviceState>(
  PtAdviceController.new,
);
