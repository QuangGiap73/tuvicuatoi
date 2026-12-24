import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../../../core/widgets/mystic_notification_dialog.dart';
import '../../../ai_chat/presentation/controllers/ai_chat_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../interpretation/presentation/controllers/interpretation_controller.dart';
import '../../domain/saved_chart.dart';
import '../controllers/my_charts_controller.dart';

/// Thao tác trên một lá số đã lưu, dùng chung cho thẻ trong Kho Lưu Trữ.
abstract final class SoMenhChartActions {
  /// Mở lá số (Thiên Bàn + luận giải).
  static void open(BuildContext context, WidgetRef ref, SavedChart chart) {
    ref.read(interpretationControllerProvider.notifier).openSaved(chart);
    context.push(AppRoute.chartResult, extra: true);
  }

  static void askAi(BuildContext context, WidgetRef ref, SavedChart chart) {
    ref.read(aiChatControllerProvider.notifier).selectChart(chart);
    context.push(AppRoute.chat);
  }

  static Future<void> delete(
    BuildContext context,
    WidgetRef ref,
    SavedChart chart,
  ) async {
    final confirmed = await MysticNotificationDialog.show<bool>(
      context,
      dialog: MysticNotificationDialog(
        header: 'KHO LÁ SỐ',
        title: 'Xóa lá số?',
        description: 'Lá số đã xóa sẽ không thể khôi phục.',
        leading: const Icon(
          Icons.delete_forever_outlined,
          color: Color(0xFFA13A2C),
          size: 38,
        ),
        cancelLabel: 'HỦY',
        confirmLabel: 'XÓA LÁ SỐ',
        onCancel: () => Navigator.of(context, rootNavigator: true).pop(false),
        onConfirm: () => Navigator.of(context, rootNavigator: true).pop(true),
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final controller = ref.read(myChartsControllerProvider.notifier);
    final ok = await controller.delete(chart.id);
    if (ok) await ref.read(authControllerProvider.notifier).refreshProfile();
    if (!context.mounted) return;
    showHeritageSnack(
      context,
      ok
          ? 'Đã xóa lá số.'
          : ref.read(myChartsControllerProvider).errorMessage ??
                'Không thể xóa lá số.',
    );
  }

  /// Menu thao tác khi giữ lâu một thẻ lá số.
  static Future<void> showMenu(
    BuildContext context,
    WidgetRef ref,
    SavedChart chart,
  ) => showModalBottomSheet<void>(
    context: context,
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
                chart.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HeritageText.serif(size: 15),
              ),
            ),
          ),
          _Tile(Icons.auto_stories_outlined, 'Xem lá số & luận giải', () {
            Navigator.pop(sheet);
            open(context, ref, chart);
          }),
          _Tile(Icons.chat_bubble_outline_rounded, 'Hỏi AI về lá số này', () {
            Navigator.pop(sheet);
            askAi(context, ref, chart);
          }),
          _Tile(Icons.delete_outline_rounded, 'Xóa lá số', () {
            Navigator.pop(sheet);
            delete(context, ref, chart);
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
