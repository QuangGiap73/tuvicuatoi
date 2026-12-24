import '../../articles/domain/article_blocks.dart';

/// Tách câu trả lời của AI (markdown rút gọn: `#`, `- `, `1. `, `**đậm**`)
/// thành các khối để vẽ. Mỗi dòng không rỗng là một khối.
List<ArticleBlock> parseAiAnswer(String text) =>
    parseArticleContent(text.split('\n'));
