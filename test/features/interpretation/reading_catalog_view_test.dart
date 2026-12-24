import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/interpretation/domain/interpretation_models.dart';
import 'package:tuvicuatoi/features/interpretation/domain/reading_catalog_view.dart';

Map<String, dynamic> _palace(String name, List<Map<String, String>> stars) => {
  'id': name,
  'name': name,
  'mainStars': stars,
};

void main() {
  test('tiến độ: tỉ lệ kẹp trong 0..1 và nhận biết mở đủ', () {
    const empty = ReadingProgress(opened: 0, total: 0);
    expect(empty.fraction, 0);
    expect(empty.isComplete, isFalse);
    const some = ReadingProgress(opened: 12, total: 35);
    expect(some.fraction, closeTo(12 / 35, 1e-9));
    const over = ReadingProgress(opened: 40, total: 35);
    expect(over.fraction, 1);
    expect(over.isComplete, isTrue);
  });

  test('nhãn chip và tiêu đề của 4 nhóm', () {
    expect(InterpretationTab.overview.chipLabel, 'Tổng Quan');
    expect(InterpretationTab.palaces.chipLabel, '12 Cung');
    expect(InterpretationTab.palaces.heading, '12 CUNG');
    expect(InterpretationTab.fortunes.chipLabel, 'Vận Hạn');
    expect(InterpretationTab.guidance.chipLabel, 'Gợi Ý');
  });

  group('palaceStarLines', () {
    test('ghép chính tinh kèm miếu/vượng, khoá theo sectionSlug', () {
      final lines = palaceStarLines({
        'palaces': {
          'Ty': _palace('MỆNH', [
            {'name': 'Vũ Khúc', 'tag': '(M)'},
            {'name': 'Tham Lang', 'tag': 'H'},
          ]),
          'Dau': _palace('TÀI BẠCH', [
            {'name': 'Liêm Trinh', 'brightness': 'Vượng Địa'},
          ]),
        },
      });
      expect(lines['cung_menh'], 'Vũ Khúc (M) · Tham Lang (H)');
      expect(lines['cung_tai_bach'], 'Liêm Trinh (V)');
      expect(lines.containsKey('cung_quan_loc'), isFalse);
    });

    test('cung không có chính tinh là Vô Chính Diệu', () {
      final lines = palaceStarLines({
        'palaces': [_palace('THIÊN DI', const [])],
      });
      expect(lines['cung_thien_di'], 'Vô Chính Diệu');
    });

    test('tên cung có tiền tố "Cung" và khác hoa/thường vẫn khớp', () {
      final lines = palaceStarLines({
        'palaces': [
          _palace('Cung Phúc Đức', [
            {'name': 'Thiên Tướng', 'tag': '(H)'},
          ]),
        ],
      });
      expect(lines['cung_phuc_duc'], 'Thiên Tướng (H)');
    });

    test('dữ liệu rỗng hoặc không có cung cho kết quả rỗng', () {
      expect(palaceStarLines(const {}), isEmpty);
      expect(palaceStarLines({'fullName': 'A'}), isEmpty);
    });
  });
}
