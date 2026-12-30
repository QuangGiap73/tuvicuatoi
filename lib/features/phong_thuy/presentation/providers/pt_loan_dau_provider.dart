import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/pt_loan_dau.dart';
import 'pt_account_scope.dart';

/// Mã các lỗi bố cục người dùng đã tích, giữ trong phiên app (xem
/// [ptAccountScopeProvider]).
class PtLoanDauController extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    ref.watch(ptAccountScopeProvider);
    return const {};
  }

  void toggle(String code) {
    if (ptLoanDauByCode(code) == null) return;
    state = state.contains(code)
        ? ({...state}..remove(code))
        : {...state, code};
  }

  void clear() {
    if (state.isNotEmpty) state = const {};
  }
}

final ptLoanDauProvider = NotifierProvider<PtLoanDauController, Set<String>>(
  PtLoanDauController.new,
);
