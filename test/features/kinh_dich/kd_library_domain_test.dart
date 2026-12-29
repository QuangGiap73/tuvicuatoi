import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_hexagram.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_hexagram_detail.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_library.dart';

import 'kd_fixtures.dart';

void main() {
  final index = kdLibrary();

  group('kdFilterHexagrams', () {
    test('không lọc: đủ 64 quẻ', () {
      expect(kdFilterHexagrams(index), hasLength(64));
    });

    test('chia đều 8 cung, mỗi cung 8 quẻ', () {
      var total = 0;
      for (final name in kdPalaceNamesInIndex(index)) {
        final inPalace = kdFilterHexagrams(index, palace: name);
        expect(inPalace, hasLength(8), reason: name);
        total += inPalace.length;
      }
      expect(total, 64);
    });

    test('tìm không dấu và theo số quẻ', () {
      final byName = kdFilterHexagrams(index, query: 'dai huu');
      expect(byName.map((h) => h.id), contains(14));
      final byId = kdFilterHexagrams(index, query: '#14');
      expect(byId.map((h) => h.id), [14]);
    });

    test('từ khóa kết hợp với cung', () {
      final h14 = index.byId(14)!;
      final hit = kdFilterHexagrams(
        index,
        query: 'dai huu',
        palace: h14.palace!.name,
      );
      expect(hit.map((h) => h.id), contains(14));
      final miss = kdFilterHexagrams(
        index,
        query: '#14',
        palace: index.byId(1)!.palace!.name == h14.palace!.name
            ? 'Cung không có'
            : index.byId(1)!.palace!.name,
      );
      expect(miss, isEmpty);
    });
  });

  group('giả lập hào động', () {
    final h14 = index.byId(14)!;

    test('quẻ tĩnh: sáu hào 7/8 và không có quẻ đích', () {
      expect(kdSimulatedLines(h14, {}), [7, 7, 7, 7, 8, 7]);
      expect(kdSimulatedTarget(index, h14, {}), isNull);
    });

    test('hào 3 động: hào dương thành 9 và quẻ đích là #38', () {
      expect(kdSimulatedLines(h14, {3}), [7, 7, 9, 7, 8, 7]);
      expect(kdSimulatedTarget(index, h14, {3})?.id, 38);
    });

    test('hào âm động thành 6; sáu hào cùng động thì ra quẻ đối', () {
      expect(kdSimulatedLines(h14, {5}), [7, 7, 7, 7, 6, 7]);
      expect(kdSimulatedTarget(index, h14, {1, 2, 3, 4, 5, 6})?.id, isNotNull);
      expect(kdSimulatedLines(h14, {1, 2, 3, 4, 5, 6}), [9, 9, 9, 9, 6, 9]);
    });
  });

  group('lưu máy: toJson ↔ fromJson', () {
    test('quẻ trong danh sách giữ nguyên mọi trường', () {
      for (final h in index.all) {
        final back = KdHexagram.fromJson(
          jsonDecode(jsonEncode(h.toJson())) as Map<String, dynamic>,
        );
        expect(back.id, h.id);
        expect(back.bits, h.bits);
        expect(back.hanVietName, h.hanVietName);
        expect(back.pureVietnameseName, h.pureVietnameseName);
        expect(back.palace?.name, h.palace?.name);
        expect(back.palace?.element, h.palace?.element);
        expect(back.palace?.shiLine, h.palace?.shiLine);
      }
    });

    test('chi tiết quẻ: raw dựng lại đúng kinh văn và Nạp Giáp tĩnh', () {
      final detail = KdHexagramDetail.fromJson(
        Map<String, dynamic>.from(kdFixture('hexagram_14')['data'] as Map),
      );
      final back = KdHexagramDetail.fromJson(
        jsonDecode(jsonEncode(detail.raw)) as Map<String, dynamic>,
      );
      expect(back.hexagram.id, 14);
      expect(back.lines, hasLength(6));
      expect(back.guaci, detail.guaci);
      expect(back.staticNapGiap?.lines, hasLength(6));
      expect(back.related.ho, detail.related.ho);
    });
  });
}

/// Tên 8 cung có trong thư viện, theo thứ tự xuất hiện.
Iterable<String> kdPalaceNamesInIndex(dynamic index) sync* {
  final seen = <String>{};
  for (final h in (index.all as List<KdHexagram>)) {
    final name = h.palace?.name;
    if (name != null && seen.add(name)) yield name;
  }
}
