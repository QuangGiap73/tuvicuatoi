import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../domain/ai_chat_suggestions.dart';
import '../providers/ai_chat_providers.dart';

/// Hàng gợi ý câu hỏi nhanh phía trên khung nhập; chạm là gửi luôn kèm cung
/// tương ứng làm `focusPalace`.
class ChatSuggestionStrip extends ConsumerWidget {
  const ChatSuggestionStrip({required this.onPick, super.key});

  final void Function(AiChatSuggestion suggestion) onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(aiChatCanSendProvider);
    return RepaintBoundary(
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: aiChatSuggestions.length,
          separatorBuilder: (_, _) => const SizedBox(width: 6),
          itemBuilder: (_, index) {
            final suggestion = aiChatSuggestions[index];
            return HeritageCapsButton(
              label: suggestion.label,
              size: HeritageCapsSize.pill,
              fontSize: 11,
              horizontalPadding: 14,
              tone: HeritageTone.gold,
              onPressed: enabled ? () => onPick(suggestion) : null,
            );
          },
        ),
      ),
    );
  }
}
