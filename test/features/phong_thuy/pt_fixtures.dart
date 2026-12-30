import 'dart:convert';
import 'dart:io';

/// Mẫu thật lấy từ máy chủ (API công khai, dữ liệu mẫu cố định, không có thông
/// tin cá nhân) trong `test/fixtures/phong_thuy/`.
Object? ptFixture(String name) =>
    jsonDecode(File('test/fixtures/phong_thuy/$name.json').readAsStringSync());

Map<String, dynamic> ptFixtureMap(String name) =>
    Map<String, dynamic>.from(ptFixture(name)! as Map);

List<Map<String, dynamic>> ptFixtureList(String name) => [
  for (final m in ptFixture(name)! as List) Map<String, dynamic>.from(m as Map),
];

/// Phần `response` của một mẫu `analyze*`.
Map<String, dynamic> ptAnalyzeResponse(String name) =>
    Map<String, dynamic>.from(ptFixtureMap(name)['response'] as Map);

/// Phần `request` đã gửi lên khi lấy mẫu.
Map<String, dynamic> ptAnalyzeRequest(String name) =>
    Map<String, dynamic>.from(ptFixtureMap(name)['request'] as Map);

/// Các mẫu `analyze` đầy đủ.
const ptAnalyzeFixtures = [
  'analyze_full',
  'analyze_no_birth',
  'analyze_female_van9',
  'analyze_kiem',
  'analyze_khong_vong',
  'analyze_the_quai',
  'analyze_door_north',
  'analyze_example_van9',
];
