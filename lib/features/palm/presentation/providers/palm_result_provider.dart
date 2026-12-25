import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/palm_repository.dart';
import '../../domain/palm_error.dart';
import '../../domain/palm_reading.dart';
import '../../domain/palm_result.dart';
import '../../state/palm_flow_state.dart';
import 'palm_scan_flow_provider.dart';

PalmResultData _fromFlow(PalmScanResult result) => PalmResultData(
  scanId: result.scanId,
  analysis: result.analysis,
  reading: result.reading,
  hand: result.hand,
  gender: result.profile.gender,
  roiImageUrl: result.analysis.roiImageUrl ?? result.upload.roiImageUrl,
  neonImageUrl: result.analysis.neonImageUrl,
);

/// Kết quả một lần quét cho màn TC-05.
///
/// * Vừa quét xong: dùng ngay kết quả của luồng quét (không gọi lại máy chủ).
/// * Mở lại lần quét cũ, hoặc "Tải lại ảnh": gọi `GET /palm/scans/{id}` để có
///   đường dẫn ảnh mới (ảnh là đường dẫn có chữ ký, hết hạn sau ít phút).
class PalmResultController extends AsyncNotifier<PalmResultData> {
  PalmResultController(this.scanId);

  final String scanId;
  CancelToken? _token;

  @override
  Future<PalmResultData> build() {
    ref.watch(authSessionUserIdProvider);
    ref.onDispose(() => _token?.cancel());
    final fresh = ref.read(palmScanFlowProvider).result;
    if (fresh != null && fresh.scanId == scanId) {
      return Future.value(_fromFlow(fresh));
    }
    return _fetch();
  }

  Future<PalmResultData> _fetch() async {
    _token?.cancel();
    final token = _token = CancelToken();
    final detail = await ref
        .read(palmRepositoryProvider)
        .scan(scanId, cancelToken: token);
    final data = PalmResultData.fromDetail(detail);
    if (data == null) throw PalmException.of(PalmErrorKind.unknown);
    return data;
  }

  /// Lấy lại dữ liệu từ máy chủ (ảnh mới, hoặc sau lỗi tải).
  ///
  /// Trả `true` khi thành công. Đã có dữ liệu mà tải lại lỗi thì giữ nguyên
  /// nội dung cũ và trả `false` để nơi gọi báo cho người dùng.
  Future<bool> reload() async {
    final previous = state;
    if (previous.isLoading) return false;
    if (!previous.hasValue) state = const AsyncLoading();
    try {
      final data = await _fetch();
      if (!ref.mounted) return false;
      state = AsyncData(data);
      return true;
    } on PalmException catch (error, stack) {
      if (!ref.mounted || error.kind == PalmErrorKind.cancelled) return false;
      state = previous.hasValue
          ? previous
          : AsyncError<PalmResultData>(error, stack);
      return false;
    }
  }

  /// Thay bài luận giải bằng bản đầy đủ sau khi mở khóa; giữ nguyên mọi thứ khác
  /// (ảnh, nét vẽ) để màn hình không nháy lại.
  void applyReading(PalmReading reading) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(current.withReading(reading));
  }

  /// Xoá lần quét (ảnh và bài luận giải) khỏi máy chủ.
  Future<void> delete() => ref.read(palmRepositoryProvider).delete(scanId);
}

final palmResultProvider = AsyncNotifierProvider.autoDispose
    .family<PalmResultController, PalmResultData, String>(
      PalmResultController.new,
      // Không tự thử lại ngầm: lỗi hiện ra cùng nút "Thử lại" cho người dùng.
      retry: (_, _) => null,
    );
