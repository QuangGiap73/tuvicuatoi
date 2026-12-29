import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/kinh_dich_repository.dart';
import '../../domain/kd_coin_toss.dart';
import '../../domain/kd_error.dart';
import '../../domain/kd_interpretation.dart';
import '../../domain/kd_yarrow.dart';
import '../../state/kd_cast_state.dart';
import 'kd_result_provider.dart';

/// Nguồn ngẫu nhiên của đồng xu. Dùng bộ sinh an toàn; test thay bằng hạt
/// giống cố định.
final kdRandomProvider = Provider<Random>((ref) => Random.secure());

/// Đồng hồ (để test cố định giờ gieo).
final kdClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Phòng gieo quẻ: 3 đồng xu, cỏ thi và Mai Hoa. Tung đồng xu / rút cỏ thi và
/// chọn hào chạy trên máy; chỉ khi đã đủ điều kiện mới gọi máy chủ để lập lá
/// quẻ (miễn phí).
class KdCastController extends Notifier<KdCastState> {
  CancelToken? _token;

  @override
  KdCastState build() {
    // Đăng xuất / đổi tài khoản thì xóa nháp; khách vừa đăng nhập thì giữ.
    ref.listen(authSessionUserIdProvider, (previous, next) {
      if (previous != null && previous != next) state = const KdCastState();
    });
    ref.onDispose(() => _token?.cancel());
    return const KdCastState();
  }

  KinhDichRepository get _repo => ref.read(kinhDichRepositoryProvider);

  void setQuestion(String value) {
    if (value == state.question) return;
    state = state.copyWith(question: value);
  }

  /// Đổi cách gieo (chỉ khi không đang chạy). Nháp của từng cách được giữ.
  void setMode(KdCastMode mode) {
    if (mode == state.mode || state.phase != KdCastPhase.collecting) return;
    state = state.copyWith(mode: mode, clearError: true);
  }

  void setMaiHoaKind(KdMaiHoaKind kind) {
    if (kind == state.maiHoaKind || state.phase != KdCastPhase.collecting) {
      return;
    }
    state = state.copyWith(maiHoaKind: kind, clearError: true);
  }

  /// Ghi chữ ở ô số thứ [index] (0..2) của Mai Hoa theo số.
  void setNumber(int index, String value) {
    if (index < 0 || index > 2 || state.numbers[index] == value) return;
    final next = [...state.numbers]..[index] = value;
    state = state.copyWith(numbers: next, clearError: true);
  }

  /// Bắt đầu tung đồng xu: chọn kết quả ngay, nhưng hào chỉ được ghi ở [land]
  /// khi đồng xu đã rơi xuống (giao diện chạy hiệu ứng ở giữa).
  KdToss? toss() {
    if (!state.canToss || state.mode != KdCastMode.coins) return null;
    final toss = KdToss.roll(ref.read(kdRandomProvider));
    state = state.copyWith(
      lastToss: toss,
      phase: KdCastPhase.rolling,
      clearError: true,
    );
    return toss;
  }

  /// Bắt đầu rút cỏ thi (ba lần biến); hào được ghi ở [land].
  KdYarrowDraw? drawYarrow() {
    if (!state.canToss || state.mode != KdCastMode.yarrow) return null;
    final draw = KdYarrowDraw.draw(ref.read(kdRandomProvider));
    state = state.copyWith(
      lastDraw: draw,
      phase: KdCastPhase.rolling,
      clearError: true,
    );
    return draw;
  }

  /// Hiệu ứng xong: ghi hào vừa tung / rút.
  void land() {
    if (!state.rolling) return;
    final value = state.mode == KdCastMode.yarrow
        ? state.lastDraw?.value
        : state.lastToss?.value;
    if (value == null) return;
    _addLine(value);
  }

  /// Gieo nhanh: tung nốt các hào còn lại, không hiệu ứng.
  void quickFill() {
    if (!state.canToss) return;
    final random = ref.read(kdRandomProvider);
    final yarrow = state.mode == KdCastMode.yarrow;
    final lines = [...state.lines];
    KdToss? lastToss;
    KdYarrowDraw? lastDraw;
    while (lines.length < KdCastState.lineCount) {
      if (yarrow) {
        lastDraw = KdYarrowDraw.draw(random);
        lines.add(lastDraw.value);
      } else {
        lastToss = KdToss.roll(random);
        lines.add(lastToss.value);
      }
    }
    state = state.copyWith(
      lines: lines,
      lastToss: lastToss,
      lastDraw: lastDraw,
      castAt: ref.read(kdClockProvider)(),
      clearError: true,
    );
  }

  /// Bỏ các hào đã gieo của cách đang chọn, làm lại từ đầu (giữ câu hỏi và
  /// nháp của các cách khác). `keepQuestion: false` xóa sạch mọi nháp.
  void reset({bool keepQuestion = true}) {
    if (!ref.mounted || state.casting) return;
    if (!keepQuestion) {
      state = const KdCastState();
      return;
    }
    state = KdCastState(
      question: state.question,
      mode: state.mode,
      maiHoaKind: state.maiHoaKind,
      coinLines: state.mode == KdCastMode.coins ? const [] : state.coinLines,
      yarrowLines: state.mode == KdCastMode.yarrow
          ? const []
          : state.yarrowLines,
      numbers: state.numbers,
    );
  }

  void _addLine(int value) {
    final lines = [...state.lines, value];
    state = state.copyWith(
      lines: lines,
      phase: KdCastPhase.collecting,
      castAt: lines.length == KdCastState.lineCount
          ? ref.read(kdClockProvider)()
          : null,
    );
  }

  /// Lập lá quẻ (cách đang chọn phải đủ điều kiện). Thành công thì lá quẻ nằm
  /// ở [kdResultProvider] và trả `true`. Gọi lặp khi đang chạy bị bỏ qua.
  Future<bool> submit() async {
    if (state.phase != KdCastPhase.collecting || !state.canSubmit) {
      return false;
    }
    // Mai Hoa lập quẻ theo thời điểm bấm nút.
    if (state.mode == KdCastMode.maiHoa) {
      state = state.copyWith(castAt: ref.read(kdClockProvider)());
    }
    final request = state.request;
    if (request == null) return false;
    final token = _token = CancelToken();
    state = state.copyWith(phase: KdCastPhase.casting, clearError: true);
    try {
      final cast = await _repo.cast(request, cancelToken: token);
      if (!ref.mounted) return false;
      ref
          .read(kdResultProvider.notifier)
          .open(cast, request: request, question: state.question);
      state = state.copyWith(phase: KdCastPhase.collecting);
      return true;
    } on KdException catch (e) {
      if (!ref.mounted || e.kind == KdErrorKind.cancelled) return false;
      state = state.copyWith(phase: KdCastPhase.collecting, error: e);
      return false;
    }
  }

  /// Câu hỏi đủ độ dài để luận giải / lưu (3–500 ký tự).
  bool get hasValidQuestion => kdIsValidQuestion(state.question);
}

final kdCastProvider =
    NotifierProvider.autoDispose<KdCastController, KdCastState>(
      KdCastController.new,
    );
