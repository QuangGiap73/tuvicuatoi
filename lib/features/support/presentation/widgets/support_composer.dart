import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../providers/support_providers.dart';

/// Thanh nhập tin theo SH-12: một khung vàng cao 56 chứa nút đính kèm ảnh,
/// ô chữ và nút "Gửi".
///
/// Chữ đang gõ và ảnh đã chọn nằm trong State của chính widget này, không đi
/// qua provider, nên gõ phím hay tin mới tới không làm cả trang dựng lại.
/// Ảnh đã chọn hiện thành ô xem trước nhỏ phía trên thanh nhập.
class SupportComposer extends ConsumerStatefulWidget {
  const SupportComposer({required this.onSend, super.key});

  /// Trả `true` nếu tin được nhận (khi đó ô nhập được xóa).
  final bool Function(String text, String? attachmentPath) onSend;

  @override
  ConsumerState<SupportComposer> createState() => _SupportComposerState();
}

class _SupportComposerState extends ConsumerState<SupportComposer> {
  final _text = TextEditingController();
  String? _attachment;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final path = await ref.read(supportImagePickerProvider)();
    if (!mounted || path == null) return;
    setState(() => _attachment = path);
  }

  void _send() {
    if (widget.onSend(_text.text, _attachment)) {
      _text.clear();
      setState(() => _attachment = null);
    } else {
      showHeritageSnack(context, 'Hãy nhập nội dung hoặc chọn ảnh để gửi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = HeritageText.sans(
      size: 12,
      weight: 500,
      color: HeritageColors.ink,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_attachment != null)
            _AttachmentPreview(
              path: _attachment!,
              onRemove: () => setState(() => _attachment = null),
            ),
          SizedBox(
            height: 56,
            child: HeritageFrame(
              style: HeritageFrameStyle.field,
              fillWidth: true,
              shadow: false,
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
              child: Center(
                child: Row(
                  children: [
                    _AttachButton(onTap: _pick),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _text,
                        maxLines: 1,
                        textInputAction: TextInputAction.send,
                        textAlignVertical: TextAlignVertical.center,
                        onSubmitted: (_) => _send(),
                        style: style,
                        cursorColor: HeritageColors.crimson,
                        cursorHeight: 16,
                        // Theme tối của app gán viền cho mọi TextField: tắt hết
                        // để không hiện viền thứ hai trong khung vàng.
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
                          hintText: 'Nhắn tin hoặc gửi ảnh biên lai...',
                          hintMaxLines: 1,
                          hintStyle: style.copyWith(
                            fontWeight: FontWeight.w400,
                            overflow: TextOverflow.ellipsis,
                            color: HeritageColors.inkMuted.withValues(
                              alpha: .75,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    HeritageCapsButton(
                      label: 'Gửi',
                      size: HeritageCapsSize.pill,
                      fontSize: 11.5,
                      horizontalPadding: 14,
                      onPressed: _send,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachButton extends StatelessWidget {
  const _AttachButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Đính kèm ảnh',
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF9E8C2), Color(0xFFE5C57B)],
          ),
          border: Border.all(color: const Color(0xFFB68B42)),
        ),
        child: const Icon(
          Icons.attach_file_rounded,
          size: 16,
          color: HeritageColors.crimson,
        ),
      ),
    ),
  );
}

class _AttachmentPreview extends StatelessWidget {
  const _AttachmentPreview({required this.path, required this.onRemove});

  final String path;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.file(
            File(path),
            width: 64,
            height: 64,
            cacheWidth: 128,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              width: 64,
              height: 64,
              color: HeritageColors.parchmentBottom,
              child: const Icon(Icons.image_outlined),
            ),
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: Semantics(
            button: true,
            label: 'Bỏ ảnh đính kèm',
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: HeritageColors.crimson,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: HeritageColors.onCrimson,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
