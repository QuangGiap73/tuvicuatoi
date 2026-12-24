import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../domain/ai_chat_message.dart';
import '../controllers/ai_chat_controller.dart';
import '../state/ai_chat_launcher_suppression.dart';
import 'chat_sheets.dart';

/// Bảng "Lịch sử trò chuyện" của lá số đang chọn (khung bottom sheet v15).
Future<void> showAiChatHistorySheet(BuildContext context) {
  final container = ProviderScope.containerOf(context);
  // Nút AI nổi nằm trên mọi route nên sẽ che nút "Xóa lịch sử" ở đáy bảng.
  container.read(aiChatLauncherSuppressionProvider.notifier).acquire();
  // Dựng một lần: `builder` của route bị gọi lại mỗi khung hoạt ảnh.
  const sheet = _HistorySheet();
  final height = MediaQuery.sizeOf(context).height * .82;
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    // Chiều cao cố định để danh sách dùng `Expanded` (cuộn lười) thay vì
    // `shrinkWrap`, vốn đo cả trăm tin nhắn một lúc.
    constraints: BoxConstraints(minHeight: height, maxHeight: height),
    builder: (_) => sheet,
  ).whenComplete(
    () => container.read(aiChatLauncherSuppressionProvider.notifier).release(),
  );
}

class _HistorySheet extends ConsumerWidget {
  const _HistorySheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) => HeritageSheetFrame(
    title: 'Lịch sử trò chuyện',
    child: Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _ChartName(),
          const SizedBox(height: 10),
          const Expanded(child: _MessageList()),
          const SizedBox(height: 12),
          _ClearButton(onPressed: () => _confirmClear(context, ref)),
        ],
      ),
    ),
  );

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final confirmed = await showChatConfirmSheet(
      context,
      title: 'Xóa lịch sử?',
      message:
          'Toàn bộ cuộc trò chuyện của lá số đang chọn sẽ bị xóa và không '
          'thể hoàn tác.',
      confirmLabel: 'Xóa lịch sử',
      cancelLabel: 'Hủy',
    );
    if (!confirmed || !context.mounted) return;
    final success = await ref
        .read(aiChatControllerProvider.notifier)
        .clearHistory();
    if (success && context.mounted) {
      showHeritageSnack(context, 'Đã xóa lịch sử của lá số này.');
    }
  }
}

class _ChartName extends ConsumerWidget {
  const _ChartName();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(
      aiChatControllerProvider.select((s) => s.selectedChart?.displayName),
    );
    return Text(
      name == null ? 'Chưa chọn lá số' : 'Lá số: $name',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: HeritageText.sans(size: 12, color: HeritageColors.inkMuted),
    );
  }
}

class _MessageList extends ConsumerWidget {
  const _MessageList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(
      aiChatControllerProvider.select(
        (state) => (messages: state.messages, loading: state.isLoadingHistory),
      ),
    );
    final messages = view.messages
        .where((message) => message.id != 'welcome')
        .toList(growable: false);
    if (messages.isEmpty) return _Empty(loading: view.loading);
    // Đảo chiều để mở ra là thấy tin mới nhất ở đáy, như màn chat.
    return ListView.separated(
      reverse: true,
      padding: EdgeInsets.zero,
      itemCount: messages.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, index) => RepaintBoundary(
        child: _HistoryMessage(message: messages[messages.length - 1 - index]),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.loading});

  final bool loading;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (loading)
          const SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: HeritageColors.crimson,
            ),
          )
        else
          const Icon(
            Icons.forum_outlined,
            size: 38,
            color: HeritageColors.bronze,
          ),
        const SizedBox(height: 10),
        Text(
          loading ? 'Đang tải lịch sử...' : 'Chưa có lịch sử trò chuyện',
          style: HeritageText.sans(
            size: 13,
            weight: 700,
            color: HeritageColors.ink,
          ),
        ),
        if (!loading) ...[
          const SizedBox(height: 4),
          Text(
            'Các câu hỏi và câu trả lời của lá số đang chọn sẽ xuất hiện '
            'tại đây.',
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 11.5,
              color: HeritageColors.inkMuted,
            ),
          ),
        ],
      ],
    ),
  );
}

class _HistoryMessage extends StatelessWidget {
  const _HistoryMessage({required this.message});

  final AiChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == AiChatRole.user;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .8,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isUser ? HeritageColors.crimson : HeritageColors.silkIvory,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: HeritageColors.gold),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(13, 10, 13, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.content,
                  style: HeritageText.sans(
                    size: 12.5,
                    color: isUser
                        ? HeritageColors.onCrimson
                        : HeritageColors.ink,
                    height: 1.45,
                  ),
                ),
                if (message.time.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      message.time,
                      style: HeritageText.sans(
                        size: 10.5,
                        color: isUser
                            ? HeritageColors.goldHighlight
                            : HeritageColors.inkMuted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ClearButton extends ConsumerWidget {
  const _ClearButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(
      aiChatControllerProvider.select(
        (state) => (
          hasMessages: state.messages.any((m) => m.id != 'welcome'),
          clearing: state.isClearingHistory,
          hasChart: state.selectedChart != null,
        ),
      ),
    );
    final enabled = view.hasMessages && !view.clearing && view.hasChart;
    return Center(
      child: HeritageCapsButton(
        label: view.clearing ? 'Đang xóa...' : 'Xóa lịch sử lá số này',
        leading: Icons.delete_outline_rounded,
        onPressed: enabled ? onPressed : null,
      ),
    );
  }
}
