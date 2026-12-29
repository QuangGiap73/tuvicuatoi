import 'package:tuvicuatoi/features/kinh_dich/data/kd_hexagram_store.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_hexagram.dart';

/// Kho lưu máy giả, nằm trong bộ nhớ: không đụng tệp thật.
class MemoryKdHexagramStore implements KdHexagramStore {
  KdStoredHexagrams? list;
  final details = <int, Map<String, dynamic>>{};
  int listWrites = 0;
  int detailWrites = 0;

  @override
  Future<KdStoredHexagrams?> readList() async => list;

  @override
  Future<void> writeList(List<KdHexagram> items) async {
    listWrites++;
    list = KdStoredHexagrams(items, DateTime.now());
  }

  @override
  Future<Map<String, dynamic>?> readDetail(int id) async => details[id];

  @override
  Future<void> writeDetail(int id, Map<String, dynamic> json) async {
    detailWrites++;
    details[id] = json;
  }
}
