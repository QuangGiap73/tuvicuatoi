import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/interpretation/domain/reading_article.dart';

void main() {
  const headline = 'Liêm Trinh – Phá Quân thủ cung Dậu hội Song Lộc';
  const p1 =
      'Tài mạch của đương số mang khí tượng khai phá mạnh mẽ. Liêm Trinh hỏa '
      'khí đứng cùng Phá Quân thủy thế tại cung Dậu.';
  const p2 = 'Xét kỹ thế đứng Tam Hợp Tỵ – Dậu – Sửu, tài lộc sinh trưởng.';

  test('tách tiêu đề lớn, thân bài và hộp lời khuyên', () {
    final article = ReadingArticle.parse(
      '$headline\n\n$p1\n\n$p2\n\nLời khuyên ứng dụng: Phân bổ 60% tích lũy.',
      sectionTitle: 'Cung Tài Bạch',
    );
    expect(article.headline, headline);
    expect(article.blocks.map((b) => b.text), [p1, p2]);
    expect(
      article.blocks.every((b) => b.kind == ArticleBlockKind.paragraph),
      isTrue,
    );
    expect(article.advice?.title, 'Lời khuyên ứng dụng');
    expect(article.advice?.body, 'Phân bổ 60% tích lũy.');
  });

  test('lời khuyên là tiêu đề riêng + đoạn kế tiếp vẫn gom vào hộp', () {
    final article = ReadingArticle.parse(
      '$headline\n\n$p1\n\nLời khuyên ứng dụng\n\nGiữ kỷ luật chi tiêu.\n\n$p2',
    );
    expect(article.advice?.title, 'Lời khuyên ứng dụng');
    expect(article.advice?.body, 'Giữ kỷ luật chi tiêu.');
    expect(article.blocks.map((b) => b.text), [p1, p2]);
  });

  test('không biến câu văn thành tiêu đề, không lặp tiêu đề mục', () {
    final plain = ReadingArticle.parse('$p1\n\n$p2');
    expect(plain.headline, isNull);
    expect(plain.blocks, hasLength(2));

    final same = ReadingArticle.parse(
      'Cung Tài Bạch\n\n$p1\n\n$p2',
      sectionTitle: 'cung tài bạch',
    );
    expect(same.headline, isNull, reason: 'đã có tên mục trên thanh công cụ');
    expect(same.blocks.first.kind, ArticleBlockKind.heading);
  });

  test('tiêu đề giữa bài thành tiêu đề phụ, đoạn cuối luôn là đoạn văn', () {
    final article = ReadingArticle.parse(
      '$p1\n\nĐiểm mạnh nổi bật\n\n$p2\n\nTài lộc',
    );
    expect(article.blocks[1].kind, ArticleBlockKind.heading);
    expect(article.blocks.last.kind, ArticleBlockKind.paragraph);
  });

  test('thời gian đọc theo số từ, tối thiểu 1 phút, rỗng thì 0', () {
    expect(ReadingArticle.parse('').readMinutes, 0);
    expect(ReadingArticle.parse('Một đoạn rất ngắn.').readMinutes, 1);
    final long = List.filled(400, 'chữ').join(' ');
    expect(ReadingArticle.parse(long).readMinutes, 3);
  });

  test('so sánh theo giá trị (provider không báo đổi khi nội dung y hệt)', () {
    expect(
      ReadingArticle.parse('$headline\n\n$p1\n\n$p2'),
      ReadingArticle.parse('$headline\n\n$p1\n\n$p2'),
    );
  });
}
