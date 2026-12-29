import 'kd_bits.dart';
import 'kd_hexagram.dart';
import 'kd_hexagram_index.dart';

/// Quẻ khớp từ khóa và (nếu có) cung đang chọn. Dùng chung cho lưới và ma trận.
List<KdHexagram> kdFilterHexagrams(
  KdHexagramIndex index, {
  String query = '',
  String? palace,
}) {
  final found = index.search(query);
  if (palace == null) return found;
  return [
    for (final h in found)
      if (h.palace?.name == palace) h,
  ];
}

/// Quẻ đích khi các hào [moving] của [hexagram] động; `null` nếu không động
/// hào nào (quẻ tĩnh) hoặc quẻ không có trong thư viện.
KdHexagram? kdSimulatedTarget(
  KdHexagramIndex index,
  KdHexagram hexagram,
  Set<int> moving,
) => moving.isEmpty ? null : index.changed(hexagram, moving);

/// Sáu hào đã gieo tương ứng với quẻ [hexagram] khi [moving] động (giá trị
/// 6/7/8/9), để lập lá quẻ từ cấu hình đang xem.
List<int> kdSimulatedLines(KdHexagram hexagram, Set<int> moving) =>
    KdBits.toLines(hexagram.bits, moving);
