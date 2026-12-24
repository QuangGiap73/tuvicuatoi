import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/text/vietnamese_fold.dart';
import 'package:tuvicuatoi/features/articles/domain/article_blocks.dart';

void main() {
  group('parseArticleContent', () {
    test('nhận ra tiêu đề, đoạn, gạch đầu dòng và mục đánh số', () {
      final blocks = parseArticleContent([
        '## 1. Bối cảnh',
        'Đoạn văn thường.',
        '- Cung Mệnh thể hiện con người.',
        '2. **Xác định chủ đề**: chọn tối đa 2 mảng.',
        '### Chiến lược',
      ]);

      expect(blocks.map((b) => b.kind), [
        ArticleBlockKind.h2,
        ArticleBlockKind.paragraph,
        ArticleBlockKind.bullet,
        ArticleBlockKind.numbered,
        ArticleBlockKind.h3,
      ]);
      expect(blocks[0].plainText, '1. Bối cảnh');
      expect(blocks[3].marker, '2.');
      expect(
        blocks[3].runs.first,
        const InlineRun('Xác định chủ đề', bold: true),
      );
    });

    test('tách đậm và nghiêng, giữ nguyên dấu * không khớp cặp', () {
      final runs = parseInline('Có **Tứ Hóa** và *Lưu niên*, giá 5 * 3');

      expect(runs, const [
        InlineRun('Có '),
        InlineRun('Tứ Hóa', bold: true),
        InlineRun(' và '),
        InlineRun('Lưu niên', italic: true),
        InlineRun(', giá 5 * 3'),
      ]);
    });

    test('*nghiêng* đầu đoạn không bị nhầm là gạch đầu dòng', () {
      final blocks = parseArticleContent(['*Thái Tuế* là sao lưu niên.']);
      expect(blocks.single.kind, ArticleBlockKind.paragraph);
      expect(blocks.single.runs.first.italic, isTrue);
    });

    test('bỏ đoạn đầu lặp lại tiêu đề bài và các đoạn rỗng', () {
      final blocks = parseArticleContent([
        '# Tử Vi Đẩu Số - Hệ Thống',
        '   ',
        'Nội dung.',
      ], title: 'Tử Vi Đẩu Số - Hệ Thống');
      expect(blocks.map((b) => b.plainText), ['Nội dung.']);
    });

    test('chỉ bỏ tiêu đề lặp ở đầu bài, không bỏ tiêu đề trùng ở giữa', () {
      final blocks = parseArticleContent([
        'Mở đầu.',
        '## Tiêu đề bài',
      ], title: 'Tiêu đề bài');
      expect(blocks, hasLength(2));
    });
  });

  test('foldVietnamese bỏ dấu và chữ hoa', () {
    expect(foldVietnamese('Tử Vi ĐẨU SỐ'), 'tu vi dau so');
    expect(foldVietnamese('Phong Thủy Ứng Dụng'), 'phong thuy ung dung');
    expect(foldVietnamese('abc 123'), 'abc 123');
  });
}
