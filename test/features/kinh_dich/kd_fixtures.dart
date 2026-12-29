import 'dart:convert';
import 'dart:io';

import 'package:tuvicuatoi/features/kinh_dich/domain/kd_hexagram.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_hexagram_index.dart';

/// Mẫu thật lấy từ máy chủ (API công khai, dữ liệu mẫu cố định) trong
/// `test/fixtures/kinh_dich/`.
Map<String, dynamic> kdFixture(String name) =>
    jsonDecode(File('test/fixtures/kinh_dich/$name.json').readAsStringSync())
        as Map<String, dynamic>;

/// Các lá quẻ mẫu: gieo 3 đồng xu (1 hào động, quẻ tĩnh, 6 hào động), Mai Hoa
/// theo số và theo giờ, cỏ thi.
const kdCastFixtures = [
  'cast_one_moving',
  'cast_static',
  'cast_all_moving',
  'cast_mai_hoa_numbers',
  'cast_mai_hoa_time',
  'cast_yarrow',
];

/// Thư viện 64 quẻ thật.
KdHexagramIndex kdLibrary() => KdHexagramIndex([
  for (final m in (kdFixture('hexagrams')['data'] as List))
    KdHexagram.fromJson(Map<String, dynamic>.from(m as Map)),
]);
