import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/speech/speech_input_controller.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../providers/ai_chat_providers.dart';

/// Thanh nhập câu hỏi theo TV-05: MỘT khung vàng chứa ô chữ, nút Mic tròn vàng
/// và nút "Gửi" đỏ son nằm gọn bên trong, ở mép phải.
///
/// Chiều cao cố định nên gõ chữ không làm đo lại phần còn lại của trang. Nút
/// Gửi luôn đỏ son như thiết kế; chỉ mờ đi khi đang chờ AI trả lời, còn ô
/// trống thì chạm vào không gửi gì. Ô chữ vẫn gõ được lúc chờ AI nên bàn
/// phím không bị đóng mỗi lần gửi.
///
/// Nút Mic nhập bằng giọng nói: lời nói được điền thẳng vào ô chữ (nối sau
/// phần đã gõ) để người dùng sửa rồi tự bấm Gửi, không tự gửi.
class ChatComposer extends ConsumerStatefulWidget {
  const ChatComposer({
    required this.controller,
    required this.onSend,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  ConsumerState<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends ConsumerState<ChatComposer> {
  /// Chữ đã gõ trước khi bấm Mic; lời nói được nối vào sau phần này.
  String _prefix = '';

  TextEditingController get _controller => widget.controller;

  void _toggleMic() {
    final speech = ref.read(speechInputProvider.notifier);
    if (ref.read(speechInputProvider).active) {
      speech.stop();
      return;
    }
    final typed = _controller.text.trimRight();
    _prefix = typed.isEmpty ? '' : '$typed ';
    speech.start();
  }

  void _send() {
    // Hủy micro trước để chữ nhận trễ không điền lại vào ô vừa được xóa.
    ref.read(speechInputProvider.notifier).cancel();
    widget.onSend();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(speechInputProvider.select((s) => s.transcript), (_, text) {
      if (text.isEmpty) return;
      final value = _prefix + text;
      _controller.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    });
    ref.listen(speechInputProvider.select((s) => s.issueSeq), (_, _) {
      final issue = ref.read(speechInputProvider).issue;
      if (issue != null) {
        showHeritageSnack(context, SpeechInputController.messageFor(issue));
      }
    });
    final listening = ref.watch(speechInputProvider.select((s) => s.active));
    final canSend = ref.watch(aiChatCanSendProvider);
    final hasChart = ref.watch(aiChatHasChartProvider);
    final style = HeritageText.sans(
      size: 12,
      weight: 500,
      color: HeritageColors.ink,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
      child: SizedBox(
        height: 56,
        child: HeritageFrame(
          style: HeritageFrameStyle.field,
          fillWidth: true,
          shadow: false,
          padding: const EdgeInsets.fromLTRB(22, 0, 14, 0),
          // Khung không tự căn giữa nội dung trong chiều cao cố định.
          child: Center(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: hasChart,
                    maxLines: 1,
                    textInputAction: TextInputAction.send,
                    textAlignVertical: TextAlignVertical.center,
                    onSubmitted: (_) => _send(),
                    style: style,
                    cursorColor: HeritageColors.crimson,
                    cursorHeight: 16,
                    // Theme tối của app gán viền cho mọi TextField: tắt hết để
                    // không hiện viền thứ hai bên trong khung vàng.
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: listening
                          ? 'Đang nghe, bạn cứ nói đi...'
                          : 'Nhập câu hỏi về lá số của bạn...',
                      hintMaxLines: 1,
                      hintStyle: style.copyWith(
                        fontWeight: FontWeight.w400,
                        overflow: TextOverflow.ellipsis,
                        color: HeritageColors.inkMuted.withValues(alpha: .75),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _MicButton(
                  listening: listening,
                  enabled: hasChart,
                  onTap: _toggleMic,
                ),
                const SizedBox(width: 6),
                HeritageCapsButton(
                  label: 'Gửi',
                  size: HeritageCapsSize.pill,
                  fontSize: 11.5,
                  horizontalPadding: 14,
                  onPressed: canSend ? _send : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Mic tròn vàng. Khi đang nghe, nút đổi sang nền đỏ son + biểu tượng ngà (đổi
/// màu tĩnh, không chạy hoạt ảnh liên tục nên không tốn pin) và đọc là "Dừng".
class _MicButton extends StatelessWidget {
  const _MicButton({
    required this.listening,
    required this.enabled,
    required this.onTap,
  });

  final bool listening;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: enabled,
    label: listening ? 'Dừng nhập bằng giọng nói' : 'Nhập bằng giọng nói',
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : .5,
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: listening
                  ? const [Color(0xFFB3202E), HeritageColors.crimson]
                  : const [Color(0xFFF9E8C2), Color(0xFFE5C57B)],
            ),
            border: Border.all(
              color: listening
                  ? HeritageColors.goldHighlight
                  : const Color(0xFFB68B42),
              width: listening ? 1.5 : 1,
            ),
          ),
          child: HeritageIcon(
            HeritageIcons.mic,
            size: 14,
            color: listening
                ? HeritageColors.silkIvory
                : HeritageColors.crimson,
          ),
        ),
      ),
    ),
  );
}
