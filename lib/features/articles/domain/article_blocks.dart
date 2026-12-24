/// Loại khối trong thân bài. Máy chủ trả `content` là mảng đoạn viết theo cú
/// pháp markdown rút gọn: `#`/`##`/`###`, `- ` (gạch đầu dòng), `1. ` (đánh số),
/// `**đậm**` và `*nghiêng*`.
enum ArticleBlockKind { h1, h2, h3, paragraph, bullet, numbered }

/// Đoạn chữ liền mạch cùng một kiểu (đậm/nghiêng).
class InlineRun {
  const InlineRun(this.text, {this.bold = false, this.italic = false});

  final String text;
  final bool bold;
  final bool italic;

  @override
  bool operator ==(Object other) =>
      other is InlineRun &&
      other.text == text &&
      other.bold == bold &&
      other.italic == italic;

  @override
  int get hashCode => Object.hash(text, bold, italic);
}

class ArticleBlock {
  const ArticleBlock(this.kind, this.runs, {this.marker});

  final ArticleBlockKind kind;
  final List<InlineRun> runs;

  /// Số thứ tự của mục đánh số ("1."), `null` với các khối khác.
  final String? marker;

  bool get isHeading =>
      kind == ArticleBlockKind.h1 ||
      kind == ArticleBlockKind.h2 ||
      kind == ArticleBlockKind.h3;

  String get plainText => runs.map((run) => run.text).join();
}

final _numbered = RegExp(r'^(\d+)[.)]\s+(.*)$', dotAll: true);
final _bullet = RegExp(r'^[-*•]\s+(.*)$', dotAll: true);
final _heading = RegExp(r'^(#{1,3})\s+(.*)$', dotAll: true);
final _inline = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*', dotAll: true);

/// Tách `content` của bài thành các khối. Đoạn đầu trùng tiêu đề bài (máy chủ
/// lặp lại tiêu đề dạng `# ...`) bị bỏ vì màn đọc đã hiện tiêu đề riêng.
List<ArticleBlock> parseArticleContent(
  List<String> paragraphs, {
  String title = '',
}) {
  final blocks = <ArticleBlock>[];
  final wanted = _normalize(title);
  for (final raw in paragraphs) {
    final text = raw.trim();
    if (text.isEmpty) continue;
    final block = _parseBlock(text);
    if (blocks.isEmpty &&
        wanted.isNotEmpty &&
        block.isHeading &&
        _normalize(block.plainText) == wanted) {
      continue;
    }
    blocks.add(block);
  }
  return List.unmodifiable(blocks);
}

ArticleBlock _parseBlock(String text) {
  final heading = _heading.firstMatch(text);
  if (heading != null) {
    final kind = switch (heading.group(1)!.length) {
      1 => ArticleBlockKind.h1,
      2 => ArticleBlockKind.h2,
      _ => ArticleBlockKind.h3,
    };
    return ArticleBlock(kind, parseInline(heading.group(2)!.trim()));
  }
  final number = _numbered.firstMatch(text);
  if (number != null) {
    return ArticleBlock(
      ArticleBlockKind.numbered,
      parseInline(number.group(2)!.trim()),
      marker: '${number.group(1)}.',
    );
  }
  final bullet = _bullet.firstMatch(text);
  // `*nghiêng*` ở đầu đoạn không phải gạch đầu dòng: cần khoảng trắng sau dấu.
  if (bullet != null) {
    return ArticleBlock(
      ArticleBlockKind.bullet,
      parseInline(bullet.group(1)!.trim()),
    );
  }
  return ArticleBlock(ArticleBlockKind.paragraph, parseInline(text));
}

/// Tách `**đậm**` và `*nghiêng*`; dấu `*` không khớp cặp được giữ nguyên.
List<InlineRun> parseInline(String text) {
  final runs = <InlineRun>[];
  var cursor = 0;
  for (final match in _inline.allMatches(text)) {
    if (match.start > cursor) {
      runs.add(InlineRun(text.substring(cursor, match.start)));
    }
    final bold = match.group(1);
    runs.add(
      bold != null
          ? InlineRun(bold, bold: true)
          : InlineRun(match.group(2)!, italic: true),
    );
    cursor = match.end;
  }
  if (cursor < text.length) runs.add(InlineRun(text.substring(cursor)));
  return List.unmodifiable(runs);
}

String _normalize(String value) => value
    .replaceFirst(RegExp(r'^#{1,3}\s+'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim()
    .toLowerCase();
