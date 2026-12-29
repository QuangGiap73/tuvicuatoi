import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/kd_hexagram_store.dart';
import '../../data/kinh_dich_repository.dart';
import '../../domain/kd_hexagram_detail.dart';
import '../../domain/kd_hexagram_index.dart';

/// Không tự thử lại ngầm: lỗi hiện ra ngay và người dùng bấm "Thử lại".
Duration? _noRetry(int retryCount, Object error) => null;

/// Bản lưu máy còn "tươi" thì dùng luôn, không gọi mạng (kinh văn gần như
/// không đổi). Quá hạn thì thử lấy bản mới, mất mạng thì vẫn dùng bản cũ.
const kdLibraryFreshFor = Duration(days: 14);

/// 64 quẻ của thư viện: ưu tiên bản lưu trên máy để mở tức thì và tra được khi
/// không có mạng. Lỗi (chưa từng tải và không có mạng) thì người dùng bấm thử
/// lại bằng `ref.invalidate`.
final kdHexagramIndexProvider = FutureProvider<KdHexagramIndex>(
  retry: _noRetry,
  (ref) async {
    final store = ref.watch(kdHexagramStoreProvider);
    final stored = await store.readList();
    final usable = stored != null && stored.isComplete;
    if (usable &&
        DateTime.now().difference(stored.savedAt).abs() < kdLibraryFreshFor) {
      return KdHexagramIndex(stored.items);
    }
    try {
      final list = await ref.watch(kinhDichRepositoryProvider).hexagrams();
      final index = KdHexagramIndex(list);
      if (index.isComplete) await store.writeList(index.all);
      return index;
    } on Object {
      if (usable) return KdHexagramIndex(stored.items);
      rethrow;
    }
  },
);

/// Kinh văn một quẻ (Quái từ, 6 hào từ, Nạp Giáp tĩnh). Kinh văn không đổi nên
/// lần đầu tải từ máy chủ rồi lưu máy, các lần sau mở thẳng từ máy.
final kdHexagramDetailProvider = FutureProvider.autoDispose
    .family<KdHexagramDetail, int>(retry: _noRetry, (ref, id) async {
      final store = ref.watch(kdHexagramStoreProvider);
      final stored = await store.readDetail(id);
      if (stored != null) {
        final detail = KdHexagramDetail.fromJson(stored);
        if (detail.hexagram.id == id && detail.lines.length == 6) return detail;
      }
      final detail = await ref.watch(kinhDichRepositoryProvider).hexagram(id);
      if (detail.raw.isNotEmpty) await store.writeDetail(id, detail.raw);
      return detail;
    });
