import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/kd_cast.dart';
import '../../domain/kd_cast_request.dart';
import '../../domain/kd_interpretation.dart';
import '../../state/kd_result_state.dart';

/// Lá quẻ đang xem. Đăng xuất hoặc đổi sang tài khoản khác thì bỏ, để người
/// sau không thấy câu hỏi của người trước. Khách vừa đăng nhập (từ chưa có tài
/// khoản sang có) thì **giữ nguyên**: họ đăng nhập chính là để luận giải lá
/// quẻ đang xem.
class KdResultController extends Notifier<KdResult?> {
  int _serial = 0;

  @override
  KdResult? build() {
    ref.listen(authSessionUserIdProvider, (previous, next) {
      if (previous != null && previous != next) state = null;
    });
    return null;
  }

  void open(
    KdCast cast, {
    KdCastRequest? request,
    String question = '',
    String? savedId,
    String interpretation = '',
    KdDomain domain = KdDomain.auto,
  }) {
    state = KdResult(
      cast: cast,
      serial: ++_serial,
      request: request,
      question: question.trim(),
      domain: domain,
      savedId: savedId,
      interpretation: interpretation,
    );
  }

  void setQuestion(String value) {
    final current = state;
    if (current != null) state = current.copyWith(question: value.trim());
  }

  void setDomain(KdDomain value) {
    final current = state;
    if (current != null && current.domain != value) {
      state = current.copyWith(domain: value);
    }
  }

  void clear() => state = null;
}

final kdResultProvider = NotifierProvider<KdResultController, KdResult?>(
  KdResultController.new,
);
