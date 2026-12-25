import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_router.dart';
import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_confirm_sheet.dart';
import '../../../../../core/widgets/heritage/heritage_snack.dart';
import '../../../domain/palm_error.dart';
import '../../../domain/palm_history_format.dart';
import '../../../domain/palm_scan.dart';
import '../../palm_confirm.dart';
import '../../providers/palm_history_provider.dart';
import 'palm_rename_sheet.dart';

/// Thao tác trên một lần quét trong lịch sử; dùng chung cho trang "Kết quả cũ"
/// và Kho Lưu Trữ.
abstract final class PalmScanActions {
  /// Mở kết quả. Lần quét chưa có luận giải (quá trình bị gián đoạn) thì không
  /// dựng được màn kết quả: báo rõ và cho xóa để quét lại.
  static Future<void> open(
    BuildContext context,
    WidgetRef ref,
    PalmScanSummary scan,
  ) async {
    if (scan.hasReading) {
      context.push(AppRoute.palmResultOf(scan.scanId));
      return;
    }
    final remove = await showPalmConfirm(
      context,
      const HeritageConfirmSheet(
        title: 'Chưa có luận giải',
        eyebrow: 'LẦN QUÉT DỞ DANG',
        tone: HeritageConfirmTone.danger,
        message:
            'Lần quét này bị gián đoạn nên chưa có bài luận giải để xem. '
            'Bạn có thể xóa nó và quét lại.',
        warningTitle: 'Xóa lần quét này?',
        bullets: ['Ảnh bàn tay và dữ liệu phân tích sẽ bị xóa khỏi máy chủ.'],
        confirmLabel: 'Xóa lần quét',
        cancelLabel: 'Đóng',
      ),
    );
    if (remove && context.mounted) await _remove(context, ref, scan);
  }

  static Future<void> rename(
    BuildContext context,
    WidgetRef ref,
    PalmScanSummary scan,
  ) async {
    final title = await showPalmRenameSheet(context, palmScanTitle(scan));
    if (title == null || title == scan.title.trim()) return;
    try {
      await ref.read(palmHistoryProvider.notifier).rename(scan.scanId, title);
      if (context.mounted) showHeritageSnack(context, 'Đã đổi tên.');
    } on PalmException catch (error) {
      if (context.mounted) showHeritageSnack(context, error.message);
    }
  }

  /// Hỏi xác nhận (nêu rõ xóa cả ảnh lẫn luận giải) rồi xóa.
  static Future<void> delete(
    BuildContext context,
    WidgetRef ref,
    PalmScanSummary scan,
  ) async {
    final ok = await showPalmConfirm(
      context,
      HeritageConfirmSheet(
        title: 'Xóa ảnh và kết quả?',
        eyebrow: 'QUYỀN XÓA THEO NĐ13',
        tone: HeritageConfirmTone.danger,
        message: '"${palmScanTitle(scan)}" sẽ bị xóa vĩnh viễn.',
        warningTitle: 'Không thể hoàn tác',
        bullets: const [
          'Ảnh bàn tay bị xóa khỏi máy chủ.',
          'Bài luận giải 16 hồi của lần quét này cũng bị xóa.',
        ],
        confirmLabel: 'Xóa vĩnh viễn',
        cancelLabel: 'Giữ lại',
      ),
    );
    if (ok && context.mounted) await _remove(context, ref, scan);
  }

  static Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    PalmScanSummary scan,
  ) async {
    try {
      await ref.read(palmHistoryProvider.notifier).remove(scan.scanId);
      if (context.mounted) {
        showHeritageSnack(context, 'Đã xóa ảnh và kết quả của lần quét này.');
      }
    } on PalmException catch (error) {
      if (context.mounted) showHeritageSnack(context, error.message);
    }
  }

  /// Menu khi giữ lâu hoặc bấm "⋯" trên thẻ.
  static Future<void> showMenu(
    BuildContext context,
    WidgetRef ref,
    PalmScanSummary scan,
  ) => showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    backgroundColor: HeritageColors.silkIvory,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                palmScanTitle(scan),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HeritageText.serif(size: 15),
              ),
            ),
          ),
          if (scan.hasReading)
            _Tile(Icons.auto_stories_outlined, 'Xem kết quả', () {
              Navigator.pop(sheet);
              open(context, ref, scan);
            }),
          _Tile(Icons.edit_outlined, 'Đổi tên', () {
            Navigator.pop(sheet);
            rename(context, ref, scan);
          }),
          _Tile(Icons.delete_outline_rounded, 'Xóa ảnh và kết quả', () {
            Navigator.pop(sheet);
            delete(context, ref, scan);
          }, danger: true),
        ],
      ),
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.label, this.onTap, {this.danger = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? const Color(0xFF9B1C1C) : HeritageColors.crimson;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        label,
        style: HeritageText.sans(
          size: 13,
          weight: 600,
          color: danger ? color : HeritageColors.ink,
        ),
      ),
      onTap: onTap,
    );
  }
}
