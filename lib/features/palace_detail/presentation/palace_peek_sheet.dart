import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/heritage/heritage_background.dart';
import '../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../ai_chat/presentation/state/ai_chat_launcher_suppression.dart';
import '../domain/palace_detail_models.dart';
import '../domain/palace_peek.dart';
import 'controllers/palace_detail_controller.dart';
import 'widgets/palace_peek_card.dart';

/// BS-02 "Soi cung X": bảng trượt từ dưới lên khi chạm một cung trên Thiên
/// Bàn. [onRead] mở màn đọc luận giải của cung đó (sau khi bảng đã đóng).
Future<void> showPalacePeekSheet(
  BuildContext context, {
  required PalaceDetailContext detail,
  required VoidCallback onRead,
}) {
  final container = ProviderScope.containerOf(context);
  container.read(palaceDetailControllerProvider.notifier).open(detail);
  // Nút AI nổi nằm trên mọi route nên sẽ che nút "Đọc luận giải" ở đáy bảng.
  container.read(aiChatLauncherSuppressionProvider.notifier).acquire();
  var read = false;
  // Dựng widget một lần: `builder` của route bị gọi lại mỗi khi route dựng
  // lại, và widget mới mỗi lần sẽ kéo theo cả cây.
  final sheet = _PalacePeekSheet(
    detail: detail,
    onRead: () {
      read = true;
      Navigator.of(context).pop();
    },
  );
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .9,
    ),
    builder: (_) => sheet,
  ).whenComplete(() {
    container.read(aiChatLauncherSuppressionProvider.notifier).release();
    if (read) onRead();
  });
}

class _PalacePeekSheet extends StatelessWidget {
  const _PalacePeekSheet({required this.detail, required this.onRead});

  final PalaceDetailContext detail;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    final peek = PalacePeek.of(detail.chart, detail.palace);
    return HeritageSheetFrame(
      title: peek.title,
      child: Flexible(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HeritageSectionTitle(peek.subtitle),
            const SizedBox(height: 14),
            Flexible(
              child: SingleChildScrollView(child: PalacePeekCard(peek: peek)),
            ),
            const SizedBox(height: 14),
            HeritageCapsButton(
              label: 'Đọc luận giải cung này',
              expand: true,
              leading: Icons.menu_book_rounded,
              onPressed: onRead,
            ),
          ],
        ),
      ),
    );
  }
}
