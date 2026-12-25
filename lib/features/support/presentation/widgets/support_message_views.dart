import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../domain/support_format.dart';
import '../state/support_chat_state.dart';

/// Tin của đội hỗ trợ: thẻ giấy dó, tên + giờ màu đồng ở đầu thẻ.
class SupportStaffMessage extends StatelessWidget {
  const SupportStaffMessage({
    required this.name,
    required this.body,
    this.time,
    this.attachmentUrl,
    this.onOpenAttachment,
    super.key,
  });

  final String name;
  final String body;
  final DateTime? time;
  final String? attachmentUrl;
  final ValueChanged<Uri>? onOpenAttachment;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: HeritageFrame(
      style: HeritageFrameStyle.cardCompact,
      fillWidth: true,
      shadow: false,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            time == null ? name : '$name · ${formatSupportTime(time!)}',
            style: HeritageText.sans(
              size: 10,
              weight: 700,
              color: HeritageColors.bronze,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: HeritageText.sans(
              size: 12,
              color: HeritageColors.ink,
              height: 1.6,
            ),
          ),
          if (attachmentUrl != null)
            _Attachment(url: attachmentUrl!, onOpen: onOpenAttachment),
        ],
      ),
    ),
  );
}

/// Tin của khách: bong bóng đỏ son căn phải. [pending] đang gửi hoặc lỗi.
class SupportUserMessage extends StatelessWidget {
  const SupportUserMessage({
    required this.body,
    required this.time,
    this.attachmentUrl,
    this.localAttachmentPath,
    this.pending,
    this.onRetry,
    this.onDiscard,
    this.onOpenAttachment,
    super.key,
  });

  final String body;
  final DateTime time;
  final String? attachmentUrl;
  final String? localAttachmentPath;
  final PendingSupportMessage? pending;
  final VoidCallback? onRetry;
  final VoidCallback? onDiscard;
  final ValueChanged<Uri>? onOpenAttachment;

  @override
  Widget build(BuildContext context) {
    final failed = pending?.failed ?? false;
    final sending = pending != null && !failed;
    return RepaintBoundary(
      child: Align(
        alignment: Alignment.centerRight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * .82,
              ),
              child: Opacity(
                opacity: sending ? .7 : 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [HeritageColors.crimson, Color(0xFF5A0F0C)],
                    ),
                    border: Border.all(
                      color: failed
                          ? HeritageColors.goldHighlight
                          : const Color(0x66F5DC93),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          sending
                              ? 'Bạn · đang gửi...'
                              : 'Bạn · ${formatSupportTime(time)}',
                          style: HeritageText.sans(
                            size: 9.5,
                            weight: 600,
                            color: HeritageColors.goldHighlight,
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (localAttachmentPath != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                File(localAttachmentPath!),
                                width: 150,
                                cacheWidth: 300,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                          ),
                        Text(
                          body,
                          style: HeritageText.sans(
                            size: 12,
                            color: HeritageColors.onCrimson,
                            height: 1.55,
                          ),
                        ),
                        if (attachmentUrl != null)
                          _Attachment(
                            url: attachmentUrl!,
                            onOpen: onOpenAttachment,
                            onDark: true,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (failed)
              _FailedRow(
                message: pending!.error!,
                onRetry: onRetry,
                onDiscard: onDiscard,
              ),
          ],
        ),
      ),
    );
  }
}

class _FailedRow extends StatelessWidget {
  const _FailedRow({required this.message, this.onRetry, this.onDiscard});

  final String message;
  final VoidCallback? onRetry;
  final VoidCallback? onDiscard;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 14,
      children: [
        Text(
          message,
          style: HeritageText.sans(
            size: 11,
            weight: 600,
            color: HeritageColors.crimson,
          ),
        ),
        _TextAction(label: 'Gửi lại', onTap: onRetry),
        _TextAction(label: 'Bỏ', onTap: onDiscard),
      ],
    ),
  );
}

class _TextAction extends StatelessWidget {
  const _TextAction({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        label,
        style: HeritageText.sans(
          size: 11.5,
          weight: 700,
          color: HeritageColors.bronze,
        ),
      ),
    ),
  );
}

/// Ảnh đính kèm của tin đã gửi; chạm để mở bản đầy đủ trong trình duyệt.
class _Attachment extends StatelessWidget {
  const _Attachment({required this.url, this.onOpen, this.onDark = false});

  final String url;
  final ValueChanged<Uri>? onOpen;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.parse(AppConfig.apiBaseUrl).resolve(url);
    return GestureDetector(
      onTap: onOpen == null ? null : () => onOpen!(uri),
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            uri.toString(),
            width: 150,
            cacheWidth: 300,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Text(
              'Ảnh đính kèm · chạm để mở',
              style: HeritageText.sans(
                size: 11,
                weight: 600,
                color: onDark
                    ? HeritageColors.goldHighlight
                    : HeritageColors.bronze,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
