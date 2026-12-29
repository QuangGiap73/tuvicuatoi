import '../../../core/text/vietnamese_fold.dart';
import 'kd_bits.dart';
import 'kd_hexagram.dart';

/// Tên 8 cung (Bát Cung) theo thứ tự Tiên Thiên.
const kdPalaceNames = [
  'Càn',
  'Đoài',
  'Ly',
  'Chấn',
  'Tốn',
  'Khảm',
  'Cấn',
  'Khôn',
];

/// Tra cứu nhanh trong 64 quẻ, hoàn toàn trên máy.
class KdHexagramIndex {
  KdHexagramIndex(Iterable<KdHexagram> hexagrams)
    : all = List.unmodifiable(
        [...hexagrams]..sort((a, b) => a.id.compareTo(b.id)),
      ) {
    for (final h in all) {
      _byId[h.id] = h;
      if (h.hasValidBits) _byBits[h.bits] = h;
      _search[h.id] = foldVietnamese(
        '${h.id} ${h.hanVietName} ${h.shortName} ${h.pureVietnameseName} '
        '${h.palace?.name ?? ''}',
      );
    }
  }

  /// 64 quẻ theo số thứ tự Văn Vương.
  final List<KdHexagram> all;
  final _byId = <int, KdHexagram>{};
  final _byBits = <String, KdHexagram>{};
  final _search = <int, String>{};

  bool get isComplete => all.length == 64;

  KdHexagram? byId(int id) => _byId[id];
  KdHexagram? byBits(String bits) => _byBits[bits];

  /// Quẻ ở ô (thượng quái, hạ quái) của ma trận 8×8 (quái 1..8).
  KdHexagram? at(int upper, int lower) {
    for (final h in all) {
      if (h.upperTrigram == upper && h.lowerTrigram == lower) return h;
    }
    return null;
  }

  /// Các quẻ thuộc cung [palaceName] ("Càn"…); rỗng nếu không có.
  List<KdHexagram> inPalace(String palaceName) => [
    for (final h in all)
      if (h.palace?.name == palaceName) h,
  ];

  /// Tìm theo số thứ tự, tên Hán Việt, tên ngắn hoặc tên thuần Việt, không
  /// phân biệt dấu và hoa thường. Chuỗi rỗng trả về cả 64 quẻ.
  List<KdHexagram> search(String query) {
    final q = foldVietnamese(query.trim());
    if (q.isEmpty) return all;
    final number = int.tryParse(q.startsWith('#') ? q.substring(1) : q);
    if (number != null) {
      final exact = _byId[number];
      return exact == null ? const [] : [exact];
    }
    return [
      for (final h in all)
        if (_search[h.id]!.contains(q)) h,
    ];
  }

  /// Biến quái khi đảo các hào động [moving] của [hexagram].
  KdHexagram? changed(KdHexagram hexagram, Iterable<int> moving) =>
      byBits(KdBits.changed(hexagram.bits, moving));

  KdHexagram? ho(KdHexagram h) => byBits(KdBits.ho(h.bits));
  KdHexagram? thac(KdHexagram h) => byBits(KdBits.thac(h.bits));
  KdHexagram? tong(KdHexagram h) => byBits(KdBits.tong(h.bits));
}
