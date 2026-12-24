import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/widgets/heritage/heritage_snack.dart';
import '../../../core/widgets/mystic_notification_dialog.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../../auth/presentation/require_authentication.dart';
import '../../horoscope/presentation/chart_save_guard.dart';
import '../../unlock/domain/unlock_request.dart';
import '../../unlock/presentation/unlock_confirm_sheet.dart';
import '../domain/interpretation_models.dart';
import 'controllers/interpretation_controller.dart';
import 'providers/reader_providers.dart';
import 'providers/reading_catalog_providers.dart';
import 'state/interpretation_state.dart';
import 'state/reading_status.dart';

/// Các thao tác của mục lục luận giải: mở bài, mở khóa lẻ/trọn bộ, lưu lá số.
/// Đọc state tại thời điểm bấm (`ref.read`), không giữ state trong widget.
abstract final class ReadingActions {
  static int _balance(WidgetRef ref) =>
      ref.read(authControllerProvider).asData?.value?.user.coinBalance ?? 0;

  static String _modeName(InterpretationMode mode) =>
      mode == InterpretationMode.everyday ? 'Bản Tinh Gọn' : 'Bản Chuyên Sâu';

  static InterpretationController _controller(WidgetRef ref) =>
      ref.read(interpretationControllerProvider.notifier);

  /// Chạm một thẻ: mở màn đọc toàn trang của mục đó (mục khóa hiện đoạn xem
  /// trước kèm nút mở khóa).
  static void openSection(
    BuildContext context,
    WidgetRef ref,
    ReadingSection section,
  ) {
    ref.read(readerSectionKeyProvider.notifier).open(section);
    context.push(AppRoute.reading);
  }

  static Future<void> saveChart(BuildContext context, WidgetRef ref) async {
    if (!requireAuthentication(
      context,
      ref,
      reason: 'Đăng nhập để lưu và đồng bộ lá số của bạn.',
    )) {
      return;
    }
    if (!await confirmChartSaveIfNeeded(context, ref) || !context.mounted) {
      return;
    }
    final success = await _controller(ref).saveCurrentChart();
    if (!context.mounted) return;
    final message = ref.read(interpretationControllerProvider).chartError;
    showHeritageSnack(
      context,
      success
          ? 'Đã lưu lá số. Bạn có thể mở khóa luận giải.'
          : message ?? 'Không thể lưu lá số.',
    );
  }

  /// "Mở trọn bộ": mở mọi mục còn khóa của lá số trong một giao dịch.
  static Future<void> unlockAll(BuildContext context, WidgetRef ref) async {
    if (!requireAuthentication(
      context,
      ref,
      reason: 'Đăng nhập để mở khóa nội dung luận giải bằng Xu.',
    )) {
      return;
    }
    final state = ref.read(interpretationControllerProvider);
    final locked = state.sections
        .where((section) => ReadingStatus.canPurchase(state, section))
        .toList(growable: false);
    if (locked.isEmpty) {
      showHeritageSnack(context, 'Bạn đã mở toàn bộ nội dung hiện có.');
      return;
    }
    if (state.context?.isSaved != true) {
      await saveChart(context, ref);
      return;
    }
    final estimatedCost = ref.read(readingBundleProvider).cost;
    final balance = _balance(ref);
    final controller = _controller(ref);
    controller.beginBundleUnlockConfirmation(locked);
    final confirmation = await showUnlockConfirmSheet(
      context,
      request: UnlockRequest(
        title: 'Mở trọn bộ ${locked.length} mục',
        note: _modeName(state.mode),
        originalCost: estimatedCost,
        balance: balance,
        featureKey: UnlockRequest.readingBundle,
      ),
    );
    if (confirmation == null || !context.mounted) {
      controller.cancelBundleUnlockConfirmation(locked);
      return;
    }
    final result = await controller.unlockBundle(
      locked,
      voucherCode: confirmation.voucherCode,
    );
    if (!context.mounted) return;
    final error = ref.read(interpretationControllerProvider).unlockError;
    final syncing = locked.any(
      (section) => controller.statusFor(section) == UnlockStatus.syncing,
    );
    final actualCost = result?.cost ?? estimatedCost;
    final savedCost = result?.saveCost ?? 0;
    final message = syncing
        ? 'Đã thanh toán, đang đồng bộ quyền đọc.'
        : result == null
        ? error ?? 'Không thể mở trọn gói luận giải.'
        : result.wasAlreadyUnlocked
        ? 'Các mục này đã được mở trước đó.'
        : 'Đã mở ${locked.length} mục với $actualCost Xu'
              '${savedCost > 0 ? ' (tiết kiệm $savedCost Xu)' : ''}'
              '${result.balance != null ? '. Số dư: ${result.balance} Xu' : ''}.';
    showHeritageSnack(
      context,
      message,
      actionLabel: result == null && balance < estimatedCost ? 'NẠP XU' : null,
      onAction: () => context.push(AppRoute.wallet),
    );
  }

  /// Mở khóa một mục bằng Xu (từ nút trong bản xem trước).
  static Future<void> unlockSection(
    BuildContext context,
    WidgetRef ref,
    ReadingSection section,
  ) async {
    if (!requireAuthentication(
      context,
      ref,
      reason: 'Đăng nhập để mở khóa nội dung luận giải bằng Xu.',
    )) {
      return;
    }
    final state = ref.read(interpretationControllerProvider);
    if (state.context?.isSaved != true) {
      final shouldSave = await MysticNotificationDialog.show<bool>(
        context,
        dialog: MysticNotificationDialog(
          header: 'MỞ KHÓA LUẬN GIẢI',
          title: 'Cần lưu lá số',
          description:
              'Lá số cần được lưu vào tài khoản trước khi mở khóa nội dung luận giải.',
          leading: const Icon(
            Icons.bookmark_add_outlined,
            color: Color(0xFF9A6512),
            size: 38,
          ),
          cancelLabel: 'ĐỂ SAU',
          confirmLabel: 'LƯU LÁ SỐ',
          onCancel: () => Navigator.of(context, rootNavigator: true).pop(false),
          onConfirm: () => Navigator.of(context, rootNavigator: true).pop(true),
        ),
      );
      if (shouldSave == true && context.mounted) await saveChart(context, ref);
      return;
    }
    final controller = _controller(ref);
    if (!controller.canPurchase(section)) {
      if (controller.statusFor(section) == UnlockStatus.syncing) {
        await _resyncSection(context, ref, section, state);
      }
      return;
    }
    final balance = _balance(ref);
    controller.beginUnlockConfirmation(section);
    final confirmation = await showUnlockConfirmSheet(
      context,
      request: UnlockRequest(
        title: section.title,
        note: _modeName(state.mode),
        originalCost: section.coinCost,
        balance: balance,
        featureKey: state.mode == InterpretationMode.everyday
            ? UnlockRequest.readingSectionEveryday
            : UnlockRequest.readingSection,
      ),
    );
    if (confirmation == null || !context.mounted) {
      controller.cancelUnlockConfirmation(section);
      return;
    }
    final result = await controller.unlock(
      section,
      voucherCode: confirmation.voucherCode,
    );
    if (!context.mounted) return;
    final error = ref.read(interpretationControllerProvider).unlockError;
    final unlocked = controller.hasReadableContent(section);
    final message = !unlocked
        ? 'Đã thanh toán, đang đồng bộ quyền đọc.'
        : result != null
        ? result.wasAlreadyUnlocked
              ? 'Mục này đã được mở khóa trước đó.'
              : 'Đã mở khóa ${section.title} với '
                    '${result.cost ?? section.coinCost} Xu'
                    '${result.balance != null ? '. Số dư: ${result.balance} Xu' : ''}.'
        : error ?? 'Không thể mở khóa nội dung.';
    showHeritageSnack(
      context,
      message,
      actionLabel: result == null && balance < section.coinCost
          ? 'NẠP XU'
          : null,
      onAction: () => context.push(AppRoute.wallet),
    );
  }

  static Future<void> _resyncSection(
    BuildContext context,
    WidgetRef ref,
    ReadingSection section,
    InterpretationState state,
  ) async {
    final controller = _controller(ref);
    final permissions = await controller.loadUnlocks();
    final key = ReadingSectionKey(
      chartId: state.context!.chartId!,
      mode: state.mode,
      groupSlug: section.groupSlug,
      sectionSlug: section.sectionSlug,
    );
    final synchronized = permissions?.contains(key) == true;
    if (synchronized) await controller.syncUnlockedContent(section);
    if (!context.mounted) return;
    showHeritageSnack(
      context,
      synchronized && controller.hasReadableContent(section)
          ? 'Nội dung đầy đủ đã được đồng bộ.'
          : synchronized
          ? 'Quyền đọc đã có, nội dung vẫn đang được đồng bộ.'
          : 'Máy chủ chưa trả quyền đọc. Bạn có thể thử tải lại sau.',
    );
  }
}
