import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/palm_repository.dart';
import '../../domain/palm_analysis.dart';
import '../../domain/palm_enums.dart';
import '../../domain/palm_error.dart';
import '../../domain/palm_viewer.dart';
import '../../state/palm_flow_state.dart';
import 'palm_draft_provider.dart';
import 'palm_history_provider.dart';
import 'palm_viewer_providers.dart';

/// Điều phối một lần quét: tải ảnh → phân tích đường → luận giải 16 hồi.
///
/// * Mỗi bước chỉ chạy một lần: lỗi ở bước nào thì "Thử lại" chạy tiếp từ
///   bước đó (không tải lại ảnh nếu ảnh đã lên máy chủ).
/// * Đổi ảnh hoặc đổi tài khoản thì bỏ kết quả cũ.
/// * Mọi lời gọi đều huỷ được; kết quả đến muộn sau khi huỷ bị bỏ qua.
class PalmScanFlow extends Notifier<PalmFlowState> {
  CancelToken? _token;

  /// Tăng mỗi lần huỷ/làm lại để bỏ qua kết quả của lượt cũ.
  int _generation = 0;

  PalmUpload? _upload;
  PalmAnalysis? _analysis;
  PalmProfile? _profile;

  @override
  PalmFlowState build() {
    ref.watch(authSessionUserIdProvider);
    ref.watch(palmDraftProvider.select((draft) => draft.photoPath));
    ref.onDispose(() => _token?.cancel());
    _forget();
    return const PalmFlowState();
  }

  void _forget() {
    _generation++;
    _token?.cancel();
    _token = null;
    _upload = null;
    _analysis = null;
    _profile = null;
  }

  /// Bắt đầu một lần quét mới với ảnh đang chọn và người đang xem.
  Future<void> start() async {
    if (state.running || state.done) return;
    if (state.failed) return retry();
    final path = ref.read(palmDraftProvider).photoPath;
    final viewer = ref.read(palmViewerProvider);
    final gender = viewer?.gender;
    if (path == null || viewer == null || gender == null) {
      state = state.copyWith(
        phase: PalmFlowPhase.failed,
        step: PalmStep.upload,
        error: PalmException.of(PalmErrorKind.unknown),
      );
      return;
    }
    await _run(path, viewer, gender, PalmStep.upload);
  }

  /// Thử lại từ bước đã lỗi.
  Future<void> retry() async {
    if (!state.failed) return;
    final path = ref.read(palmDraftProvider).photoPath;
    final viewer = ref.read(palmViewerProvider);
    final gender = viewer?.gender;
    if (path == null || viewer == null || gender == null) return;
    await _run(path, viewer, gender, state.step);
  }

  /// Dừng giữa chừng (người dùng thoát màn quét).
  void cancel() {
    if (!state.running) return;
    _forget();
    state = const PalmFlowState();
  }

  Future<void> _run(
    String path,
    PalmViewer viewer,
    PalmGender gender,
    PalmStep from,
  ) async {
    final generation = ++_generation;
    final token = _token = CancelToken();
    final repository = ref.read(palmRepositoryProvider);
    final took = Map<PalmStep, Duration>.of(state.took)
      ..removeWhere((step, _) => step.index >= from.index);
    bool stale() => generation != _generation || !ref.mounted;

    state = PalmFlowState(phase: PalmFlowPhase.running, step: from, took: took);
    var step = from;
    try {
      final timer = Stopwatch();

      Future<T> timed<T>(PalmStep which, Future<T> Function() call) async {
        step = which;
        if (!stale()) {
          state = state.copyWith(step: which, clearError: true);
        }
        timer
          ..reset()
          ..start();
        final value = await call();
        if (stale()) throw const _Stale();
        took[which] = timer.elapsed;
        state = state.copyWith(took: Map.of(took));
        return value;
      }

      if (from == PalmStep.upload) {
        _upload = await timed(
          PalmStep.upload,
          () => repository.upload(path, cancelToken: token),
        );
        final upload = _upload!;
        if (!upload.isValidPalm) {
          throw PalmException.of(PalmErrorKind.noHand);
        }
        // Tay do máy chủ nhận ra; thiếu thì lấy tay Tiên Thiên của giới tính.
        final hand =
            upload.detectedHand ??
            (gender == PalmGender.male ? PalmHand.left : PalmHand.right);
        _profile = PalmProfile(
          gender: gender,
          hand: hand,
          birthYear: viewer.birth?.year,
          birthMonth: viewer.birth?.month,
          birthDay: viewer.birth?.day,
        );
      }
      final upload = _upload!;
      final profile = _profile!;

      if (from.index <= PalmStep.analyze.index) {
        _analysis = await timed(
          PalmStep.analyze,
          () => repository.analyze(upload.scanId, profile, cancelToken: token),
        );
      }

      final reading = await timed(
        PalmStep.interpret,
        () => repository.interpret(upload.scanId, profile, cancelToken: token),
      );
      state = state.copyWith(
        phase: PalmFlowPhase.done,
        clearError: true,
        result: PalmScanResult(
          upload: upload,
          analysis: _analysis!,
          reading: reading,
          profile: profile,
        ),
      );
      // Lần quét mới đã nằm trên máy chủ: làm mới "Kết quả cũ" / Kho Lưu Trữ.
      unawaited(ref.read(palmHistoryProvider.notifier).load());
    } on _Stale {
      return;
    } on PalmException catch (error) {
      if (stale() || error.kind == PalmErrorKind.cancelled) return;
      state = state.copyWith(
        phase: PalmFlowPhase.failed,
        step: step,
        error: error,
      );
    } on Object {
      if (stale()) return;
      state = state.copyWith(
        phase: PalmFlowPhase.failed,
        step: step,
        error: PalmException.of(PalmErrorKind.unknown),
      );
    }
  }
}

/// Lượt chạy đã bị huỷ/thay thế: dừng im lặng.
class _Stale implements Exception {
  const _Stale();
}

final palmScanFlowProvider = NotifierProvider<PalmScanFlow, PalmFlowState>(
  PalmScanFlow.new,
);
