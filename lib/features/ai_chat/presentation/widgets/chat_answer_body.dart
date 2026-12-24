import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../articles/domain/article_blocks.dart';
import '../../domain/ai_answer_blocks.dart';

/// Thân câu trả lời của AI: tiêu đề (Lora đỏ son), đoạn, gạch đầu dòng, danh
/// sách đánh số, chữ **đậm** và *nghiêng*. Chỉ phân tích lại khi chữ đổi
/// (khi đang stream thì mỗi lần gộp token), còn lại dùng lại kết quả cũ.
class ChatAnswerBody extends StatefulWidget {
  const ChatAnswerBody({required this.text, super.key});

  final String text;

  @override
  State<ChatAnswerBody> createState() => _ChatAnswerBodyState();
}

class _ChatAnswerBodyState extends State<ChatAnswerBody> {
  late String _parsedText = widget.text;
  late List<ArticleBlock> _blocks = parseAiAnswer(widget.text);

  @override
  void didUpdateWidget(ChatAnswerBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != _parsedText) {
      _parsedText = widget.text;
      _blocks = parseAiAnswer(widget.text);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < _blocks.length; i++)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : _gap(_blocks[i])),
          child: _BlockView(block: _blocks[i]),
        ),
    ],
  );

  static double _gap(ArticleBlock block) => switch (block.kind) {
    ArticleBlockKind.h1 || ArticleBlockKind.h2 => 12,
    ArticleBlockKind.h3 => 10,
    ArticleBlockKind.bullet || ArticleBlockKind.numbered => 5,
    ArticleBlockKind.paragraph => 9,
  };
}

class _BlockView extends StatelessWidget {
  const _BlockView({required this.block});

  final ArticleBlock block;

  @override
  Widget build(BuildContext context) {
    if (block.isHeading) {
      return Text.rich(
        _spans(block.runs, _headingStyle(block.kind)),
        style: _headingStyle(block.kind),
      );
    }
    final body = _bodyStyle;
    final text = Text.rich(_spans(block.runs, body), style: body);
    if (block.kind == ArticleBlockKind.paragraph) return text;
    final marker = block.kind == ArticleBlockKind.numbered
        ? block.marker!
        : '•';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 20,
          child: Text(
            marker,
            style: body.copyWith(
              color: HeritageColors.crimson,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(child: text),
      ],
    );
  }

  static TextStyle get _bodyStyle => HeritageText.sans(
    size: 13.5,
    weight: 400,
    color: HeritageColors.ink,
    height: 1.55,
  );

  static TextStyle _headingStyle(ArticleBlockKind kind) => HeritageText.serif(
    size: kind == ArticleBlockKind.h3 ? 14 : 15.5,
    weight: 700,
    color: HeritageColors.crimson,
    height: 1.35,
  );

  static TextSpan _spans(List<InlineRun> runs, TextStyle base) => TextSpan(
    children: [
      for (final run in runs)
        TextSpan(
          text: run.text,
          style: TextStyle(
            fontWeight: run.bold ? FontWeight.w700 : null,
            fontStyle: run.italic ? FontStyle.italic : null,
          ),
        ),
    ],
  );
}
