import 'package:flutter/foundation.dart';

enum ArticleBlockKind { heading, paragraph }

@immutable
class ArticleBlock {
  const ArticleBlock(this.kind, this.text);

  final ArticleBlockKind kind;
  final String text;

  @override
  bool operator ==(Object other) =>
      other is ArticleBlock && other.kind == kind && other.text == text;

  @override
  int get hashCode => Object.hash(kind, text);
}

/// Hộp "Lời khuyên ứng dụng" tách khỏi thân bài.
@immutable
class ArticleAdvice {
  const ArticleAdvice({required this.title, required this.body});

  final String title;
  final String body;

  @override
  bool operator ==(Object other) =>
      other is ArticleAdvice && other.title == title && other.body == body;

  @override
  int get hashCode => Object.hash(title, body);
}

/// Bài luận giải đã tách khối để màn đọc trình bày: tiêu đề lớn, thân bài,
/// hộp lời khuyên và thời gian đọc. Chỉ **suy ra** từ chính văn bản máy chủ
/// trả về, không thêm hay bớt nội dung.
@immutable
class ReadingArticle {
  const ReadingArticle({
    required this.headline,
    required this.blocks,
    required this.advice,
    required this.wordCount,
  });

  static const empty = ReadingArticle(
    headline: null,
    blocks: [],
    advice: null,
    wordCount: 0,
  );

  final String? headline;
  final List<ArticleBlock> blocks;
  final ArticleAdvice? advice;
  final int wordCount;

  bool get isEmpty => blocks.isEmpty && advice == null && headline == null;

  /// Số phút đọc (~180 từ/phút), tối thiểu 1.
  int get readMinutes => wordCount == 0 ? 0 : (wordCount / 180).ceil();

  /// [sectionTitle] để không lặp lại tiêu đề đã có trên thanh công cụ.
  factory ReadingArticle.parse(String text, {String sectionTitle = ''}) {
    final raw = _split(text);
    if (raw.isEmpty) return empty;
    final words = RegExp(r'\S+').allMatches(text).length;

    var rest = List<String>.of(raw);
    String? headline;
    if (rest.length >= 3 &&
        _looksLikeHeading(rest.first) &&
        _norm(rest.first) != _norm(sectionTitle)) {
      headline = rest.removeAt(0).trim();
    }

    ArticleAdvice? advice;
    final blocks = <ArticleBlock>[];
    for (var i = 0; i < rest.length; i++) {
      final block = rest[i];
      if (advice == null) {
        final inline = _inlineAdvice(block);
        if (inline != null) {
          advice = inline;
          continue;
        }
        if (_looksLikeHeading(block) &&
            _adviceLabel.hasMatch(block) &&
            i + 1 < rest.length) {
          advice = ArticleAdvice(title: block.trim(), body: rest[i + 1].trim());
          i++;
          continue;
        }
      }
      blocks.add(
        ArticleBlock(
          i < rest.length - 1 && _looksLikeHeading(block)
              ? ArticleBlockKind.heading
              : ArticleBlockKind.paragraph,
          block.trim(),
        ),
      );
    }
    return ReadingArticle(
      headline: headline,
      blocks: List.unmodifiable(blocks),
      advice: advice,
      wordCount: words,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ReadingArticle &&
      other.headline == headline &&
      other.advice == advice &&
      other.wordCount == wordCount &&
      listEquals(other.blocks, blocks);

  @override
  int get hashCode =>
      Object.hash(headline, advice, wordCount, Object.hashAll(blocks));

  static final _adviceLabel = RegExp(
    r'^\s*(lời khuyên|gợi ý ứng dụng|ứng dụng thực tế)',
    caseSensitive: false,
  );

  static ArticleAdvice? _inlineAdvice(String block) {
    if (!_adviceLabel.hasMatch(block)) return null;
    final colon = block.indexOf(':');
    if (colon <= 0 || colon > 48) return null;
    final body = block.substring(colon + 1).trim();
    if (body.isEmpty) return null;
    return ArticleAdvice(title: block.substring(0, colon).trim(), body: body);
  }

  static List<String> _split(String source) => source
      .replaceAll('\r\n', '\n')
      .split(RegExp(r'\n\s*\n'))
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .toList(growable: false);

  /// Một dòng ngắn, không kết thúc bằng dấu câu, bắt đầu bằng chữ hoa: kiểu
  /// tiêu đề mà engine trả về.
  static bool _looksLikeHeading(String value) {
    final normalized = value.trim();
    if (normalized.contains('\n') || normalized.length > 120) return false;
    if (normalized.split(RegExp(r'\s+')).length > 20) return false;
    if (RegExp(r'[.!?…][\"”’)]?$').hasMatch(normalized)) return false;
    if (normalized.contains(':') &&
        normalized.indexOf(':') < normalized.length - 1) {
      return false;
    }
    return RegExp(r'^[A-ZÀ-ỸĐ0-9]').hasMatch(normalized);
  }

  static String _norm(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
