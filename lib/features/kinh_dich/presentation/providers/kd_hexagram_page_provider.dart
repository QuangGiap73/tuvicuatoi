import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/kinh_dich_repository.dart';
import '../../domain/kd_cast_request.dart';
import '../../domain/kd_error.dart';
import '../../domain/kd_hexagram.dart';
import '../../domain/kd_library.dart';
import 'kd_cast_provider.dart';
import 'kd_result_provider.dart';

/// "Lập lá quẻ từ cấu hình này": gọi `cast` (miễn phí, không cần đăng nhập) với
/// 6 hào dựng từ quẻ và các hào động đang bật. Một lệnh mỗi lúc.
class KdHexagramCastController extends Notifier<bool> {
  @override
  bool build() => false;

  /// Trả lỗi (hoặc `null` khi lá quẻ đã mở sẵn trong [kdResultProvider]).
  Future<KdException?> cast(KdHexagram hexagram, Set<int> moving) async {
    if (state) return null;
    state = true;
    try {
      final request = KdCastRequest.threeCoins(
        kdSimulatedLines(hexagram, moving),
        timestamp: ref.read(kdClockProvider)(),
      );
      final cast = await ref.read(kinhDichRepositoryProvider).cast(request);
      if (!ref.mounted) return null;
      ref.read(kdResultProvider.notifier).open(cast, request: request);
      return null;
    } on KdException catch (e) {
      return e;
    } finally {
      if (ref.mounted) state = false;
    }
  }
}

final kdHexagramCastProvider =
    NotifierProvider.autoDispose<KdHexagramCastController, bool>(
      KdHexagramCastController.new,
    );
