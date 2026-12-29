import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/kinh_dich_repository.dart';
import '../../domain/kd_error.dart';
import '../../domain/kd_interpretation.dart';
import '../../domain/kd_reading.dart';
import '../../state/kd_save_state.dart';
import 'kd_interpret_provider.dart';
import 'kd_journal_provider.dart';
import 'kd_result_provider.dart';

/// Lưu lá quẻ đang xem (kèm bài luận giải nếu có) vào Sổ Quẻ.
///
/// Lưu lần đầu tạo bản mới; lưu tiếp (vd. sau khi có bài luận giải) cập nhật
/// **cùng mã**, nên không bao giờ nhân đôi trong sổ. Mỗi lúc chỉ một lần lưu.
class KdSaveController extends Notifier<KdSaveState> {
  @override
  KdSaveState build() {
    final serial = ref.watch(kdResultProvider.select((r) => r?.serial));
    final saved = serial == null ? null : ref.read(kdResultProvider)?.savedId;
    if (saved != null) {
      final hasText = (ref.read(kdResultProvider)?.interpretation ?? '')
          .trim()
          .isNotEmpty;
      return KdSaveState(
        phase: KdSavePhase.saved,
        savedId: saved,
        savedWithInterpretation: hasText,
      );
    }
    return const KdSaveState();
  }

  bool get canSave {
    final result = ref.read(kdResultProvider);
    return result != null &&
        kdIsValidQuestion(result.question) &&
        ref.read(authSessionUserIdProvider) != null &&
        !state.saving;
  }

  /// Lưu hoặc cập nhật. Trả `true` khi máy chủ đã nhận.
  Future<bool> save() async {
    final result = ref.read(kdResultProvider);
    if (!canSave || result == null) return false;
    final serial = result.serial;
    final interp = ref.read(kdInterpretProvider);
    final withText = interp.hasText;
    state = KdSaveState(
      phase: KdSavePhase.saving,
      savedId: state.savedId,
      savedWithInterpretation: state.savedWithInterpretation,
    );
    try {
      final id = await ref
          .read(kinhDichRepositoryProvider)
          .saveReading(
            KdSaveRequest(
              cast: result.cast,
              question: result.question,
              domain: result.domain,
              interpretation: withText ? interp.text : null,
              id: state.savedId,
            ),
          );
      if (!ref.mounted || ref.read(kdResultProvider)?.serial != serial) {
        return false;
      }
      state = KdSaveState(
        phase: KdSavePhase.saved,
        savedId: id,
        savedWithInterpretation: withText || state.savedWithInterpretation,
      );
      ref.read(kdJournalProvider.notifier).markStale();
      return true;
    } on KdException catch (e) {
      if (!ref.mounted || ref.read(kdResultProvider)?.serial != serial) {
        return false;
      }
      state = KdSaveState(
        phase: KdSavePhase.failed,
        savedId: state.savedId,
        savedWithInterpretation: state.savedWithInterpretation,
        error: e,
      );
      return false;
    }
  }
}

final kdSaveProvider = NotifierProvider<KdSaveController, KdSaveState>(
  KdSaveController.new,
);
