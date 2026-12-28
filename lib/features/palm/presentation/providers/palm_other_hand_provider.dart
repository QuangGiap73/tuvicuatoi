import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/palm_repository.dart';
import '../../domain/palm_compare.dart';
import '../../domain/palm_error.dart';
import '../../domain/palm_result.dart';
import 'palm_history_provider.dart';
import 'palm_result_provider.dart';

/// Kết quả của lần quét tay còn lại để so sánh; `null` nếu chưa quét tay kia.
///
/// Chỉ được dựng khi người dùng mở lớp "So Sánh 2 Tay" (autoDispose), nên
/// không tốn thêm lời gọi mạng cho người không dùng tới.
class PalmOtherHandController extends AsyncNotifier<PalmResultData?> {
  PalmOtherHandController(this.scanId);

  final String scanId;
  CancelToken? _token;

  @override
  Future<PalmResultData?> build() async {
    ref.watch(authSessionUserIdProvider);
    ref.onDispose(() => _token?.cancel());
    final current = ref.read(palmResultProvider(scanId)).asData?.value;
    if (current == null) return null;

    // Đổi state của provider khác không được làm ngay trong lúc đang dựng.
    await Future<void>.microtask(() {});
    if (!ref.mounted) return null;
    await ref.read(palmHistoryProvider.notifier).ensureLoaded();
    if (!ref.mounted) return null;
    final items = ref.read(palmHistoryProvider).items;
    final pick = pickOtherHandScan(
      items,
      currentScanId: scanId,
      hand: current.hand,
      gender: current.gender,
    );
    if (pick == null) return null;

    final token = _token = CancelToken();
    final detail = await ref
        .read(palmRepositoryProvider)
        .scan(pick.scanId, cancelToken: token);
    final data = PalmResultData.fromDetail(detail);
    if (data == null) throw PalmException.of(PalmErrorKind.unknown);
    return data;
  }

  /// Lấy lại (ảnh hết hạn, hoặc sau lỗi).
  Future<bool> reload() async {
    ref.invalidateSelf();
    try {
      await future;
      return true;
    } on Object {
      return false;
    }
  }
}

final palmOtherHandProvider = AsyncNotifierProvider.autoDispose
    .family<PalmOtherHandController, PalmResultData?, String>(
      PalmOtherHandController.new,
      retry: (_, _) => null,
    );
