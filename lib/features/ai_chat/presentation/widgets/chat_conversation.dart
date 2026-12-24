import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/ai_chat_message.dart';
import '../controllers/ai_chat_controller.dart';
import '../state/ai_chat_state.dart';
import 'chat_chart_header.dart';
import 'chat_history_sheet.dart';
import 'chat_message_cards.dart';
import 'chat_states.dart';

/// Số tin tối đa dựng trong màn chat. Lịch sử đồng bộ từ Cloud có thể dài cả
/// trăm tin; cuộn xuống cuối một danh sách như vậy buộc phải ước lượng và dựng
/// rất nhiều thẻ một lúc. Phần cũ hơn vẫn xem được (cuộn lười) trong bảng
/// "Lịch sử trò chuyện".
const chatVisibleMessages = 40;

/// Danh sách hội thoại. Mỗi tin nằm trong `RepaintBoundary` riêng và chỉ tin
/// đang stream được dựng lại theo từng đợt token; các tin cũ đứng yên.
class ChatConversation extends ConsumerWidget {
  const ChatConversation({
    required this.scrollController,
    required this.onSoiCung,
    required this.onPickChart,
    super.key,
  });

  final ScrollController scrollController;
  final void Function(AiChatMessage message) onSoiCung;
  final VoidCallback onPickChart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chat = ref.watch(
      aiChatControllerProvider.select(
        (state) => (
          messages: state.messages,
          chartName: state.selectedChart?.displayName,
          phase: state.phase,
          waiting: state.isWaitingForFirstToken,
          streamingId: state.streamingMessage?.id,
        ),
      ),
    );
    final messages = chat.messages;
    if (chat.chartName == null) {
      return ChatNoChartState(onPick: onPickChart);
    }
    final onlyWelcome = messages.length == 1 && messages.single.id == 'welcome';
    if (chat.phase == AiChatPhase.loadingChart ||
        (chat.phase == AiChatPhase.loadingHistory && onlyWelcome)) {
      return const ChatLoadingState(
        message: 'Đang tải lá số và lịch sử trò chuyện...',
      );
    }

    final hidden = messages.length > chatVisibleMessages
        ? messages.length - chatVisibleMessages
        : 0;
    final shown = messages.length - hidden;
    // Thẻ lá số là tin đầu danh sách: cuộn xuống là nó trượt đi, nhường chỗ
    // cho phần đọc; cuộn lên đầu thì hiện lại.
    final older = hidden > 0 ? 1 : 0;
    final lead = 1 + older;
    final extra = chat.streamingId != null || chat.waiting ? 1 : 0;
    return ListView.separated(
      controller: scrollController,
      physics: _physics(context),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      itemCount: lead + shown + extra,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == 0) return const ChatChartHeader();
        if (older == 1 && index == 1) return _OlderHint(hidden: hidden);
        final i = index - lead;
        if (i >= shown) {
          final id = chat.streamingId;
          return id == null
              ? const ChatTypingCard()
              : _AnswerItem(key: ValueKey(id), onSoiCung: onSoiCung);
        }
        final message = messages[hidden + i];
        if (message.id == 'welcome') {
          return ChatGreetingCard(
            key: const ValueKey('welcome'),
            name: chat.chartName!,
          );
        }
        if (message.role == AiChatRole.user) {
          return ChatUserBubble(key: ValueKey(message.id), message: message);
        }
        return _AnswerItem(
          key: ValueKey(message.id),
          message: message,
          onSoiCung: onSoiCung,
        );
      },
    );
  }

  static ScrollPhysics _physics(BuildContext context) {
    final platform = Theme.of(context).platform;
    final bouncing =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
    return AlwaysScrollableScrollPhysics(
      parent: bouncing
          ? const BouncingScrollPhysics()
          : const ClampingScrollPhysics(),
    );
  }
}

/// Một câu trả lời của AI, cả khi đang stream lẫn khi đã xong. Dùng CHUNG một
/// loại widget (cùng khóa, cùng vị trí) cho hai giai đoạn nên khi AI trả lời
/// xong, thẻ được cập nhật tại chỗ thay vì bị dựng lại và đo lại toàn bộ chữ
/// (câu trả lời dài sẽ khựng một nhịp nếu bị dựng lại).
class _AnswerItem extends ConsumerWidget {
  const _AnswerItem({required this.onSoiCung, this.message, super.key});

  /// `null`: đang stream, đọc tin từ state; khác `null`: tin đã hoàn tất.
  final AiChatMessage? message;
  final void Function(AiChatMessage message) onSoiCung;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Chỉ thẻ đang stream mới theo dõi state; các thẻ cũ không dựng lại theo
    // từng đợt token.
    final current =
        message ??
        ref.watch(
          aiChatControllerProvider.select((state) => state.streamingMessage),
        );
    if (current == null) return const SizedBox.shrink();
    final isFinal = current.status != AiChatMessageStatus.streaming;
    return ChatAnswerCard(
      message: current,
      onSoiCung: isFinal && current.palace != null
          ? () => onSoiCung(current)
          : null,
    );
  }
}

/// Báo còn tin cũ hơn đã được thu gọn, mở bảng lịch sử để xem đủ.
class _OlderHint extends StatelessWidget {
  const _OlderHint({required this.hidden});

  final int hidden;

  @override
  Widget build(BuildContext context) => Center(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showAiChatHistorySheet(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        child: Text(
          '$hidden tin cũ hơn · Xem trong Lịch sử',
          style: HeritageText.sans(
            size: 11,
            weight: 600,
            color: HeritageColors.bronze,
          ),
        ),
      ),
    ),
  );
}
