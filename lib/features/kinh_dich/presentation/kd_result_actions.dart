import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/router/auth_route_policy.dart';
import '../../../core/widgets/heritage/heritage_confirm_sheet.dart';
import '../../../core/widgets/heritage/heritage_snack.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../domain/kd_error.dart';
import '../domain/kd_interpretation.dart';
import 'providers/kd_entitlement_provider.dart';
import 'providers/kd_interpret_provider.dart';
import 'providers/kd_result_provider.dart';
import 'providers/kd_save_provider.dart';
import 'widgets/result/kd_question_sheet.dart';
import 'widgets/result/kd_unlock_sheet.dart';

/// Các thao tác của màn lá quẻ cần hỏi người dùng (đăng nhập, câu hỏi, xác
/// nhận trả phí). Tách khỏi widget để mỗi widget chỉ lo hiển thị.
abstract final class KdResultActions {
  static bool _signedIn(WidgetRef ref) =>
      ref.read(authSessionUserIdProvider) != null;

  /// Mời đăng nhập rồi quay lại đúng lá quẻ này (lá quẻ được giữ nguyên khi
  /// khách vừa đăng nhập).
  static void goLogin(BuildContext context, String reason) {
    showHeritageSnack(context, reason);
    context.go(AuthRoutePolicy.loginLocation(AppRoute.kinhDichResult));
  }

  /// Bảo đảm lá quẻ có câu hỏi hợp lệ, hỏi người dùng nếu chưa có.
  static Future<bool> ensureQuestion(
    BuildContext context,
    WidgetRef ref, {
    String? reason,
  }) async {
    final result = ref.read(kdResultProvider);
    if (result == null) return false;
    if (kdIsValidQuestion(result.question)) return true;
    final asked = await showKdQuestionSheet(
      context,
      initial: result.question,
      reason: reason ?? 'Luận giải và lưu sổ cần biết bạn đang hỏi điều gì.',
    );
    if (asked == null) return false;
    ref.read(kdResultProvider.notifier).setQuestion(asked);
    return context.mounted;
  }

  /// Bấm "Luận giải": đăng nhập → câu hỏi → xác nhận → chạy. Chỉ trừ Xu khi
  /// người dùng bấm nút chính trong bảng xác nhận.
  static Future<void> interpret(BuildContext context, WidgetRef ref) async {
    if (!_signedIn(ref)) {
      goLogin(context, 'Đăng nhập để luận giải lá quẻ.');
      return;
    }
    final controller = ref.read(kdInterpretProvider.notifier);
    if (ref.read(kdInterpretProvider).running) return;
    final entitlements = ref.read(kdEntitlementProvider.notifier);
    if (ref.read(kdEntitlementProvider).entitlement == null) {
      await entitlements.refresh();
      if (!context.mounted) return;
    }
    final entitlement = ref.read(kdEntitlementProvider).entitlement;
    if (entitlement == null) {
      showHeritageSnack(
        context,
        'Chưa kiểm tra được số dư và quyền lợi. Hãy thử lại.',
      );
      return;
    }
    if (!await ensureQuestion(context, ref) || !context.mounted) return;
    final result = ref.read(kdResultProvider);
    if (result == null || result.request == null) return;
    controller.dismissFailure();
    // Câu hỏi mới nhập có thể làm đổi nguồn trừ phí: dùng số liệu mới nhất.
    final choice = await showKdUnlockSheet(
      context,
      entitlement: ref.read(kdEntitlementProvider).entitlement ?? entitlement,
      domain: result.domain,
      question: result.question,
      purchasing: ref.read(kdEntitlementProvider).purchasing,
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case KdUnlockChoice.interpret:
        await controller.run();
      case KdUnlockChoice.topUp:
        await context.push(AppRoute.coinPackages);
        if (context.mounted) entitlements.refresh();
      case KdUnlockChoice.buyPack:
        await buyPack(context, ref);
    }
  }

  /// Mua combo 5 lượt sau khi xác nhận. Không tự luận giải ngay: người dùng
  /// bấm lại để dùng một lượt.
  static Future<void> buyPack(BuildContext context, WidgetRef ref) async {
    final entitlement = ref.read(kdEntitlementProvider).entitlement;
    if (entitlement == null) return;
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HeritageConfirmSheet(
        eyebrow: 'KINH DỊCH',
        title: 'Mua combo luận giải',
        message:
            'Combo gồm ${entitlement.pack5Credits} lượt luận giải chuyên sâu, '
            'tiết kiệm 20% so với mua lẻ.',
        confirmLabel: 'Mua · ${kdCoinText(entitlement.pack5Cost)} Xu',
        coin: HeritageCoinCost(
          balance: entitlement.coinBalance,
          cost: entitlement.pack5Cost,
        ),
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final error = await ref.read(kdEntitlementProvider.notifier).purchasePack();
    if (!context.mounted) return;
    if (error != null) {
      final uncertain =
          error.kind == KdErrorKind.timeout ||
          error.kind == KdErrorKind.offline ||
          error.kind == KdErrorKind.unknown;
      showHeritageSnack(
        context,
        uncertain
            ? 'Chưa nhận được xác nhận từ máy chủ. Hãy xem lại số dư và lượt '
                  'combo trước khi thử lại.'
            : error.message,
      );
      return;
    }
    showHeritageSnack(
      context,
      'Đã mua combo. Bấm "Luận giải" để dùng một lượt.',
    );
  }

  /// Bấm "Lưu Sổ Quẻ" (hoặc cập nhật khi có bài luận mới).
  static Future<bool> save(BuildContext context, WidgetRef ref) async {
    if (!_signedIn(ref)) {
      goLogin(context, 'Đăng nhập để lưu lá quẻ vào Sổ Quẻ.');
      return false;
    }
    if (ref.read(kdSaveProvider).saving) return false;
    if (!await ensureQuestion(context, ref) || !context.mounted) return false;
    final ok = await ref.read(kdSaveProvider.notifier).save();
    if (!context.mounted) return ok;
    showHeritageSnack(
      context,
      ok
          ? 'Đã lưu vào Sổ Quẻ.'
          : (ref.read(kdSaveProvider).error?.message ??
                'Chưa lưu được. Vui lòng thử lại.'),
    );
    return ok;
  }
}
