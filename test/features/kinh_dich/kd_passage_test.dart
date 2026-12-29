import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_passage.dart';

import 'kd_fixtures.dart';

void main() {
  KdCast cast(String name) => KdCast.fromBody(kdFixture(name));

  test(
    '1 hào động: hào từ của hào động là phần chính, quái từ biến là phụ',
    () {
      final p = kdChuHyPassages(cast('cast_one_moving'));
      expect(p, hasLength(2));
      expect(p[0].isPrimary, isTrue);
      expect(p[0].title, contains('Hào từ'));
      expect(p[0].title, contains('Hỏa Thiên Đại Hữu'));
      expect(p[0].text, isNotEmpty);
      expect(p[0].translation, isNotEmpty);
      expect(p[1].isPrimary, isFalse);
      expect(p[1].title, contains('Quái từ'));
      expect(p[1].title, contains('Hỏa Trạch Khuê'));
    },
  );

  test('quẻ tĩnh: đọc Quái từ của bản quái', () {
    final p = kdChuHyPassages(cast('cast_static'));
    expect(p.first.isPrimary, isTrue);
    expect(p.first.title, startsWith('Quái từ'));
    expect(p.first.text, isNotEmpty);
  });

  test('mọi lá quẻ mẫu đều có ít nhất một đoạn chính với nội dung', () {
    for (final name in kdCastFixtures) {
      final p = kdChuHyPassages(cast(name));
      expect(p, isNotEmpty, reason: name);
      expect(p.where((e) => e.isPrimary), hasLength(1), reason: name);
      for (final e in p) {
        expect(e.text.trim(), isNotEmpty, reason: '$name ${e.title}');
      }
    }
  });

  test('lá quẻ thiếu kinh văn thì trả danh sách rỗng, không ném lỗi', () {
    final body = kdFixture('cast_one_moving');
    final data = Map<String, dynamic>.from(body['data'] as Map)
      ..['content'] = <String, dynamic>{};
    expect(kdChuHyPassages(KdCast.fromJson(data)), isEmpty);
  });

  test('nhãn quan hệ hào biến: biết thì dịch, lạ thì đọc được', () {
    expect(kdBianRelationLabel('HOA_TIEN_THAN'), 'Hóa Tiến Thần');
    expect(kdBianRelationLabel('HOA_THOAI_THAN'), 'Hóa Thoái Thần');
    expect(kdBianRelationLabel(null), '');
    expect(kdBianRelationLabel(''), '');
    expect(kdBianRelationLabel('SOMETHING_NEW'), 'Something New');
  });
}
