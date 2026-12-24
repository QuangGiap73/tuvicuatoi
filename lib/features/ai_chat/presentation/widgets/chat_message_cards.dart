import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../domain/ai_chat_message.dart';
import 'chat_answer_body.dart';

/// Lời chào mở đầu của Quốc sư (thay cho tin `welcome` mặc định của state).
class ChatGreetingCard extends StatelessWidget {
  const ChatGreetingCard({required this.name, super.key});

  /// Tên đương số; rỗng thì chào chung.
  final String name;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: HeritageFrame(
      style: HeritageFrameStyle.cardCompact,
      fillWidth: true,
      shadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const HeritageIcon(
                HeritageIcons.lotusSmall,
                size: 14,
                color: HeritageColors.bronze,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'LỜI CHÀO TỪ QUỐC SƯ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HeritageText.sans(
                    size: 10.5,
                    weight: 700,
                    color: HeritageColors.bronze,
                    letterSpacing: .6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            name.isEmpty
                ? 'Chào con. Ta đã xem trọn 12 cung trên lá số này. Con muốn '
                      'vấn đạo về công danh, tài lộc hay nhân duyên?'
                : 'Chào $name. Ta đã xem trọn 12 cung trên lá số của con. Con '
                      'muốn vấn đạo về công danh, tài lộc hay nhân duyên?',
            style: HeritageText.sans(
              size: 13.5,
              color: HeritageColors.ink,
              height: 1.55,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Câu hỏi của người dùng: bong bóng đỏ son căn phải.
class ChatUserBubble extends StatelessWidget {
  const ChatUserBubble({required this.message, super.key});

  final AiChatMessage message;

  @override
  Widget build(BuildContext context) {
    final failed = message.status == AiChatMessageStatus.failed;
    return RepaintBoundary(
      child: Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * .8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              HeritageFrame(
                style: HeritageFrameStyle.tileCrimson,
                shadow: false,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                child: Text(
                  message.content,
                  style: HeritageText.sans(
                    size: 13.5,
                    color: HeritageColors.onCrimson,
                    height: 1.5,
                  ),
                ),
              ),
              if (failed)
                Padding(
                  padding: const EdgeInsets.only(top: 4, right: 6),
                  child: Text(
                    'Chưa gửi được câu hỏi này',
                    style: HeritageText.sans(
                      size: 10.5,
                      weight: 600,
                      color: HeritageColors.crimson,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Câu trả lời của AI trong khung vàng; chân thẻ có "Soi cung X →" khi câu hỏi
/// gắn với một cung, và giờ trả lời.
class ChatAnswerCard extends StatelessWidget {
  const ChatAnswerCard({required this.message, this.onSoiCung, super.key});

  final AiChatMessage message;

  /// `null`: không hiện liên kết "Soi cung" (đang stream, hoặc hỏi chung).
  final VoidCallback? onSoiCung;

  @override
  Widget build(BuildContext context) {
    final palace = message.palace;
    final showFooter =
        (onSoiCung != null && palace != null) || message.time.isNotEmpty;
    return RepaintBoundary(
      child: HeritageFrame(
        style: HeritageFrameStyle.cardCompact,
        fillWidth: true,
        shadow: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ChatAnswerBody(text: message.content),
            if (showFooter) ...[
              const SizedBox(height: 10),
              const Divider(height: 1, thickness: 1, color: Color(0x44C9A35B)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: onSoiCung == null || palace == null
                          ? const SizedBox.shrink()
                          : Semantics(
                              button: true,
                              label: 'Soi cung $palace',
                              excludeSemantics: true,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onSoiCung,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.visibility_outlined,
                                        size: 15,
                                        color: HeritageColors.crimson,
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          'Soi cung $palace',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: HeritageText.sans(
                                            size: 11.5,
                                            weight: 700,
                                            color: HeritageColors.crimson,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        size: 16,
                                        color: HeritageColors.crimson,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                  if (message.time.isNotEmpty)
                    Text(
                      message.time,
                      style: HeritageText.sans(
                        size: 10.5,
                        color: HeritageColors.inkMuted,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Thẻ chờ token đầu tiên của câu trả lời.
class ChatTypingCard extends StatelessWidget {
  const ChatTypingCard({super.key});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Align(
      alignment: Alignment.centerLeft,
      child: HeritageFrame(
        style: HeritageFrameStyle.cardCompact,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(26, 16, 26, 18),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: HeritageColors.crimson,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'Quốc sư đang luận giải…',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HeritageText.sans(
                  size: 12,
                  color: HeritageColors.inkMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
