import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/palm_repository.dart';
import '../../domain/palm_error.dart';
import '../../domain/palm_mole.dart';
import '../../state/palm_mole_state.dart';
import 'palm_result_provider.dart';

/// Chấm và luận giải nốt ruồi của một lần quét.
///
/// * Các ghim chỉ nằm trong bộ nhớ cho tới khi bấm phân tích; kết quả do máy
///   chủ lưu cùng lần quét nên mở lại vẫn thấy (và dựng lại đúng các ghim).
/// * Kéo ghim cập nhật state mỗi khung hình nhưng chỉ lớp ghim (tối đa
///   [palmMaxMoles] chấm) được dựng lại, ảnh thì không.
/// * Mỗi lần chỉ một lệnh phân tích; rời màn thì huỷ.
class PalmMoleController extends Notifier<PalmMoleState> {
  PalmMoleController(this.scanId);

  final String scanId;
  CancelToken? _token;
  int _seq = 0;

  PalmRepository get _repo => ref.read(palmRepositoryProvider);

  @override
  PalmMoleState build() {
    ref.onDispose(() => _token?.cancel());
    final saved = ref
        .read(palmResultProvider(scanId))
        .asData
        ?.value
        .reading
        .moleAnalysis;
    if (saved == null) return const PalmMoleState();
    final pins = [for (final i in saved.items) PalmMolePin.fromItem(i)];
    _seq = pins.length;
    return PalmMoleState(pins: pins, analysis: saved);
  }

  String _nextId() {
    while (true) {
      final id = 'mole_${++_seq}';
      if (state.pinById(id) == null) return id;
    }
  }

  /// Thêm nốt tại (x, y) chuẩn hoá và chọn nó. Trả mã nốt, hoặc `null` khi đã
  /// đủ [palmMaxMoles] hoặc đang phân tích.
  String? addPin(double x, double y) {
    if (state.isFull || state.isAnalyzing) return null;
    final pin = PalmMolePin(
      id: _nextId(),
      x: x.clamp(0.0, 1.0),
      y: y.clamp(0.0, 1.0),
    );
    state = state.copyWith(
      pins: [...state.pins, pin],
      selectedId: pin.id,
      phase: PalmMolePhase.editing,
      changedSinceAnalysis: true,
      clearMessage: true,
    );
    return pin.id;
  }

  void select(String? id) {
    if (id == state.selectedId) return;
    state = id == null
        ? state.copyWith(clearSelected: true)
        : state.copyWith(selectedId: id);
  }

  void movePin(String id, double x, double y) {
    if (state.isAnalyzing) return;
    _replace(id, (p) => p.copyWith(x: x.clamp(0.0, 1.0), y: y.clamp(0.0, 1.0)));
  }

  void setTone(String id, PalmMoleTone v) =>
      _replace(id, (p) => p.copyWith(tone: v));
  void setElevation(String id, PalmMoleElevation v) =>
      _replace(id, (p) => p.copyWith(elevation: v));
  void setSize(String id, PalmMoleSize v) =>
      _replace(id, (p) => p.copyWith(size: v));
  void setHidden(String id, PalmMoleHidden v) =>
      _replace(id, (p) => p.copyWith(hidden: v));

  /// Ghi các đặc điểm đã chọn trong bảng chỉnh vào nốt (một lần đổi state).
  void updatePin(
    String id, {
    PalmMoleTone? tone,
    PalmMoleElevation? elevation,
    PalmMoleSize? size,
    PalmMoleHidden? hidden,
  }) => _replace(
    id,
    (p) => p.copyWith(
      tone: tone,
      elevation: elevation,
      size: size,
      hidden: hidden,
    ),
  );

  void _replace(String id, PalmMolePin Function(PalmMolePin) change) {
    if (state.isAnalyzing || state.pinById(id) == null) return;
    state = state.copyWith(
      pins: [for (final p in state.pins) p.id == id ? change(p) : p],
      changedSinceAnalysis: true,
    );
  }

  void removePin(String id) {
    if (state.isAnalyzing || state.pinById(id) == null) return;
    state = state.copyWith(
      pins: [
        for (final p in state.pins)
          if (p.id != id) p,
      ],
      clearSelected: state.selectedId == id,
      changedSinceAnalysis: true,
    );
  }

  /// Gửi các nốt lên máy chủ để luận giải. Trả `true` khi có kết quả mới.
  Future<bool> analyze() async {
    if (!state.canAnalyze) return false;
    _token?.cancel();
    final token = _token = CancelToken();
    final result = ref.read(palmResultProvider(scanId)).asData?.value;
    state = state.copyWith(
      phase: PalmMolePhase.analyzing,
      clearMessage: true,
      clearSelected: true,
    );
    try {
      final analysis = await _repo.analyzeMoles(
        scanId,
        state.pins,
        hand: result?.hand,
        gender: result?.gender,
        cancelToken: token,
      );
      if (!ref.mounted) return false;
      state = state.copyWith(
        phase: PalmMolePhase.done,
        analysis: analysis,
        changedSinceAnalysis: false,
      );
      return true;
    } on PalmException catch (error) {
      if (!ref.mounted || error.kind == PalmErrorKind.cancelled) return false;
      state = state.copyWith(
        phase: PalmMolePhase.error,
        message: error.message,
      );
      return false;
    }
  }

  /// Trang kết quả đã mở xong: về lại trạng thái chỉnh sửa để lần sau còn
  /// phát hiện được kết quả mới.
  void acknowledgeDone() {
    if (state.phase == PalmMolePhase.done) {
      state = state.copyWith(phase: PalmMolePhase.editing);
    }
  }

  /// Xoá toàn bộ nốt và kết quả đã lưu. Trả `true` khi xoá xong.
  Future<bool> clear() async {
    if (state.isAnalyzing) return false;
    if (state.analysis != null) {
      try {
        await _repo.clearMoles(scanId);
      } on PalmException catch (error) {
        if (!ref.mounted) return false;
        state = state.copyWith(
          phase: PalmMolePhase.error,
          message: error.message,
        );
        return false;
      }
      if (!ref.mounted) return false;
    }
    state = const PalmMoleState();
    return true;
  }
}

final palmMoleProvider = NotifierProvider.autoDispose
    .family<PalmMoleController, PalmMoleState, String>(
      PalmMoleController.new,
      retry: (_, _) => null,
    );
