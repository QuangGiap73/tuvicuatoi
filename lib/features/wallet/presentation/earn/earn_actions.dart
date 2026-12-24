import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/share/share_text.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../domain/wallet_models.dart';
import '../wallet_controller.dart';

export '../../../../core/share/share_text.dart' show shareTextProvider;

/// Thao tác của màn Kiếm Xu. Đọc state tại lúc bấm (`ref.read`), không giữ
/// state trong widget.
abstract final class EarnActions {
  static Future<void> checkIn(BuildContext context, WidgetRef ref) async {
    final message = await ref.read(walletControllerProvider.notifier).checkIn();
    if (!context.mounted) return;
    _say(context, message ?? ref.read(walletControllerProvider).error);
  }

  /// "Tham gia ngay" / "Nhận thưởng" của một nhiệm vụ do máy chủ cấp.
  static Future<void> mission(
    BuildContext context,
    WidgetRef ref,
    CoinMission mission,
  ) async {
    final controller = ref.read(walletControllerProvider.notifier);
    if (mission.canVerify) {
      final message = await controller.claimMission(mission);
      if (!context.mounted) return;
      _say(context, message ?? ref.read(walletControllerProvider).error);
      return;
    }
    final message = await controller.startMission(mission);
    if (!context.mounted) return;
    if (message == null) {
      _say(context, ref.read(walletControllerProvider).error);
      return;
    }
    switch (mission.actionType) {
      case 'NAVIGATE_CREATE':
        context.push(AppRoute.createChart);
        return;
      case 'NAVIGATE_PROFILE':
        context.push(AppRoute.personalProfile);
        return;
      case 'READ_NEWS':
        context.push(
          '${AppRoute.articles}'
          '?missionCode=${Uri.encodeQueryComponent(mission.code)}',
        );
        return;
    }
    final uri = Uri.tryParse(mission.targetUrl);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) _say(context, 'Không thể mở liên kết nhiệm vụ.');
      return;
    }
    await controller.recordMissionAction(mission);
  }

  static Future<void> copyCode(BuildContext context, String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (context.mounted) {
      showHeritageSnack(context, 'Đã sao chép mã mời $code.');
    }
  }

  static Future<void> shareCode(
    BuildContext context,
    WidgetRef ref, {
    required String code,
    required int reward,
  }) async {
    final bonus = reward > 0 ? ' cùng nhận +$reward Xu' : '';
    try {
      await ref.read(shareTextProvider)(
        'Mình đang dùng Tử Vi Của Tôi. Nhập mã mời $code khi đăng ký để '
        'hai đứa$bonus nhé!',
      );
    } catch (_) {
      if (context.mounted) {
        showHeritageSnack(context, 'Không mở được bảng chia sẻ.');
      }
    }
  }

  static void _say(BuildContext context, String? message) {
    if (message != null && message.isNotEmpty) {
      showHeritageSnack(context, message);
    }
  }
}
