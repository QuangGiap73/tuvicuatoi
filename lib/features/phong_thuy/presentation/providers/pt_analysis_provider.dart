import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/birth/birth_profile.dart';
import '../../../auth/domain/auth_user.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/phong_thuy_repository.dart';
import '../../domain/pt_error.dart';
import '../../domain/pt_loan_dau.dart';
import '../../domain/pt_request.dart';
import '../../state/pt_analysis_state.dart';
import '../../state/pt_profile_state.dart';
import 'pt_account_scope.dart';
import 'pt_hub_provider.dart';
import 'pt_loan_dau_provider.dart';

/// Hồ sơ ngôi nhà. Đăng nhập rồi thì điền sẵn ngày sinh và giới tính từ hồ sơ
/// bản mệnh (chỉ khi người dùng chưa tự nhập).
class PtProfileController extends Notifier<PtHouseProfile> {
  bool _touched = false;

  @override
  PtHouseProfile build() {
    ref.watch(ptAccountScopeProvider);
    _touched = false;
    final initial = PtHouseProfile.initial(DateTime.now());
    // Đăng nhập xong sau khi vào trang thì vẫn điền được.
    ref.listen(authControllerProvider, (_, next) {
      if (!_touched) state = _prefill(state, next.asData?.value);
    });
    return _prefill(initial, ref.read(authControllerProvider).asData?.value);
  }

  /// Ngày sinh + giới tính trong hồ sơ tài khoản; null nếu thiếu một trong hai
  /// (không điền nửa chừng).
  static (BirthDate, PtGender)? ownerFromSession(AuthSession? session) {
    final user = session?.user;
    if (user == null) return null;
    final birth = BirthDate.tryParse(user.birthDate);
    final gender = switch (BirthGender.tryParse(user.gender)) {
      BirthGender.male => PtGender.nam,
      BirthGender.female => PtGender.nu,
      null => null,
    };
    return birth != null && gender != null ? (birth, gender) : null;
  }

  static PtHouseProfile _prefill(PtHouseProfile base, AuthSession? session) {
    final owner = ownerFromSession(session);
    return owner == null
        ? base
        : base.withOwner(birth: owner.$1, gender: owner.$2);
  }

  /// Lưu một lượt cả bảng "Thông tin nhà" (chỉ một lần gọi phân tích).
  void applyHouse({
    required int buildYear,
    required int annualYear,
    BirthDate? birth,
    PtGender? gender,
  }) {
    if (!PtHouseProfile.validBuildYear(buildYear) ||
        !PtHouseProfile.validAnnualYear(annualYear)) {
      return;
    }
    _set(
      state
          .copyWith(buildYear: buildYear, annualYear: annualYear)
          .withOwner(birth: birth, gender: gender),
    );
  }

  void _set(PtHouseProfile next) {
    _touched = true;
    if (next != state) state = next;
  }

  void setBuildYear(int year) {
    if (PtHouseProfile.validBuildYear(year)) {
      _set(state.copyWith(buildYear: year));
    }
  }

  void setAnnualYear(int year) {
    if (PtHouseProfile.validAnnualYear(year)) {
      _set(state.copyWith(annualYear: year));
    }
  }

  void setBirth(BirthDate? birth) =>
      _set(state.withOwner(birth: birth, gender: state.gender));

  void setGender(PtGender? gender) =>
      _set(state.withOwner(birth: state.birth, gender: gender));

  void clearOwner() => _set(state.withOwner());

  void setChart(PtChartChoice chart) => _set(state.copyWith(chart: chart));
}

final ptProfileProvider = NotifierProvider<PtProfileController, PtHouseProfile>(
  PtProfileController.new,
);

/// Thời gian chờ sau lần chỉnh cuối rồi mới gọi máy chủ (gộp các lần kéo).
final ptAnalyzeDebounceProvider = Provider<Duration>(
  (_) => const Duration(milliseconds: 500),
);

/// Gọi `analyze` (miễn phí, công khai) mỗi khi số đo hoặc hồ sơ đổi. Gộp các
/// thay đổi dồn dập, hủy lần gọi cũ khi có số đo mới, bỏ qua kết quả đến muộn.
class PtAnalysisController extends Notifier<PtAnalysisState> {
  Timer? _timer;
  CancelToken? _token;
  int _seq = 0;
  int _gen = 0;
  bool _disposed = false;
  PtAnalyzeRequest? _lastRequest;

  @override
  PtAnalysisState build() {
    ref.watch(ptAccountScopeProvider);
    // Dựng lại (đổi tài khoản) thì làm như mới.
    _disposed = false;
    _lastRequest = null;
    ref.onDispose(() {
      _disposed = true;
      _timer?.cancel();
      _token?.cancel();
    });
    ref.listen(ptMeasureProvider, (_, _) => _schedule());
    ref.listen(ptProfileProvider, (_, _) => _schedule());
    ref.listen(ptLoanDauProvider, (_, _) => _schedule());
    _schedule(first: true);
    return const PtAnalysisState();
  }

  PtAnalyzeRequest _request() => ref
      .read(ptProfileProvider)
      .toRequest(
        ref.read(ptMeasureProvider).facingDeg,
        issueCodes: ptLoanDauOrdered(ref.read(ptLoanDauProvider)),
      );

  void _schedule({bool first = false}) {
    final request = _request();
    // Không đổi gì so với kết quả đang có thì khỏi gọi lại.
    if (!first && request == _lastRequest && !state.hasError) {
      _dropPending(request);
      return;
    }
    _timer?.cancel();
    _token?.cancel();
    final wait = first ? Duration.zero : ref.read(ptAnalyzeDebounceProvider);
    final gen = ++_gen;
    if (wait == Duration.zero) {
      // Không chờ: chạy ngay sau khung hiện tại (không tạo bộ hẹn giờ).
      scheduleMicrotask(() {
        if (!_disposed && gen == _gen) _run(request);
      });
    } else {
      _timer = Timer(wait, () => _run(request));
    }
    if (!first && state.status != PtAnalysisStatus.idle) {
      state = PtAnalysisState(
        status: PtAnalysisStatus.loading,
        analysis: state.analysis,
        request: request,
      );
    }
  }

  /// Người dùng đổi đi rồi đổi lại trước khi có kết quả mới: bỏ lần gọi đang
  /// chờ (không thì kết quả của thông số đã bỏ sẽ đè lên) và giữ kết quả cũ.
  void _dropPending(PtAnalyzeRequest request) {
    _timer?.cancel();
    _token?.cancel();
    ++_gen;
    ++_seq;
    if (state.status == PtAnalysisStatus.loading) {
      state = PtAnalysisState(
        status: PtAnalysisStatus.ready,
        analysis: state.analysis,
        request: request,
      );
    }
  }

  Future<void> _run(PtAnalyzeRequest request) async {
    final seq = ++_seq;
    final token = _token = CancelToken();
    state = PtAnalysisState(
      status: PtAnalysisStatus.loading,
      analysis: state.analysis,
      request: request,
    );
    try {
      final result = await ref
          .read(phongThuyRepositoryProvider)
          .analyze(request, cancelToken: token);
      if (seq != _seq) return;
      _lastRequest = request;
      state = PtAnalysisState(
        status: PtAnalysisStatus.ready,
        analysis: result,
        request: request,
      );
    } on PtException catch (e) {
      if (seq != _seq || e.kind == PtErrorKind.cancelled) return;
      _lastRequest = null;
      state = PtAnalysisState(
        status: PtAnalysisStatus.failed,
        request: request,
        error: e,
      );
    }
  }

  /// Thử lại sau lỗi (nút "Thử lại").
  void retry() {
    _timer?.cancel();
    _token?.cancel();
    unawaited(_run(_request()));
  }
}

final ptAnalysisProvider =
    NotifierProvider<PtAnalysisController, PtAnalysisState>(
      PtAnalysisController.new,
    );
