import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/router/auth_route_policy.dart';
import '../../../core/widgets/heritage/heritage_confirm_sheet.dart';
import '../../../core/widgets/heritage/heritage_snack.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../domain/pt_compass.dart';
import '../domain/pt_entitlement.dart';
import '../domain/pt_format.dart';
import '../domain/pt_request.dart';
import '../state/pt_hub_state.dart';
import 'providers/pt_advisor_provider.dart';
import 'providers/pt_entitlement_provider.dart';

/// Các thao tác của phần Tư Vấn cần hỏi người dùng (đăng nhập, xác nhận trả
/// phí, nạp Xu). Tách khỏi widget để widget chỉ lo hiển thị.
abstract final class PtAdvisorActions {
  static const _noWallet =
      'Chưa kiểm tra được số dư và quyền lợi. Hãy thử lại.';

  static bool _signedIn(WidgetRef ref) =>
      ref.read(authSessionUserIdProvider) != null;

  /// Sang đăng nhập rồi quay lại đúng phần Tư Vấn. Số đo giữ trong phiên app
  /// nên không mất. Phải dùng `go`: mở chồng bằng `push` thì lúc đang đăng nhập
  /// router đẩy về màn chờ và sau đó về trang chủ.
  static void goLogin(BuildContext context) {
    showHeritageSnack(
      context,
      'Đăng nhập để nhận tư vấn. Số đo của bạn vẫn được giữ.',
    );
    context.go(
      AuthRoutePolicy.loginLocation(
        '${AppRoute.phongThuy}?part=${PtHubPart.advisor.key}',
      ),
    );
  }

  /// Bấm "Nhận tư vấn": đăng nhập → xác nhận → gửi. Chỉ trừ Xu / lượt khi người
  /// dùng bấm nút chính trong bảng xác nhận.
  static Future<void> submit(BuildContext context, WidgetRef ref) async {
    if (!_signedIn(ref)) return goLogin(context);
    if (ref.read(ptAdviceProvider).running) return;
    final wallet = ref.read(ptEntitlementProvider.notifier);
    if (ref.read(ptEntitlementProvider).entitlement == null) {
      await wallet.refresh();
      if (!context.mounted) return;
    }
    final entitlement = ref.read(ptEntitlementProvider).entitlement;
    if (entitlement == null || !entitlement.authenticated) {
      showHeritageSnack(context, _noWallet);
      wallet.refresh();
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final confirmed = await _confirm(
      context,
      _adviseSheet(entitlement, ref.read(ptAdviseHouseProvider)),
    );
    if (confirmed != true || !context.mounted) return;
    if (!entitlement.canAffordNext) return topUp(context, ref);
    await ref.read(ptAdviceProvider.notifier).submit();
  }

  /// Mua combo 5 lượt sau khi xác nhận. Không tự tư vấn ngay: người dùng bấm
  /// lại để dùng một lượt.
  static Future<void> buyPack(BuildContext context, WidgetRef ref) async {
    if (!_signedIn(ref)) return goLogin(context);
    final wallet = ref.read(ptEntitlementProvider);
    final entitlement = wallet.entitlement;
    if (entitlement == null || !entitlement.authenticated) {
      showHeritageSnack(context, _noWallet);
      ref.read(ptEntitlementProvider.notifier).refresh();
      return;
    }
    if (wallet.purchasing || ref.read(ptAdviceProvider).running) return;
    final cost = entitlement.pack5Cost;
    if (entitlement.coinBalance < cost) {
      showHeritageSnack(
        context,
        'Cần ${ptCoinText(cost)} Xu để mua combo, bạn đang có '
        '${ptCoinText(entitlement.coinBalance)} Xu.',
        actionLabel: 'Nạp Xu',
        onAction: () {
          if (context.mounted) topUp(context, ref);
        },
      );
      return;
    }
    final confirmed = await _confirm(
      context,
      HeritageConfirmSheet(
        eyebrow: 'PHONG THỦY',
        title: 'Mua combo tư vấn',
        message:
            'Combo gồm ${entitlement.pack5Credits} lượt tư vấn nhà ở, tiết kiệm '
            '20% so với mua lẻ.',
        confirmLabel: 'Mua · ${ptCoinText(cost)} Xu',
        coin: HeritageCoinCost(balance: entitlement.coinBalance, cost: cost),
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final error = await ref.read(ptEntitlementProvider.notifier).purchasePack();
    if (!context.mounted) return;
    showHeritageSnack(
      context,
      error == null
          ? 'Đã mua combo. Bấm nút nhận tư vấn để dùng một lượt.'
          : ptMayHaveCharged(error)
          ? 'Chưa nhận được xác nhận từ máy chủ. Hãy xem lại số dư và lượt '
                'combo trước khi thử lại.'
          : error.message,
    );
  }

  /// Mở màn nạp Xu rồi đọc lại số dư khi quay về.
  static Future<void> topUp(BuildContext context, WidgetRef ref) async {
    await context.push(AppRoute.coinPackages);
    if (context.mounted) ref.read(ptEntitlementProvider.notifier).refresh();
  }

  static Future<bool?> _confirm(
    BuildContext context,
    HeritageConfirmSheet sheet,
  ) => showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => sheet,
  );

  static HeritageConfirmSheet _adviseSheet(
    PtEntitlement e,
    PtAdviseRequest house,
  ) {
    final facing = house.analysis.facingDeg;
    final rooms = house.measuredRooms.length;
    final issues = house.analysis.loanDauIssueCodes.length;
    final usesCoins = !e.nextChargeSource.isFree;
    return HeritageConfirmSheet(
      eyebrow: 'PHONG THỦY',
      title: 'Nhận tư vấn nhà ở',
      message:
          '${house.propertyType.label} · hướng '
          '${PtCompassReading.at(facing).facing.direction} '
          '(${ptFormatDeg(facing)}°) · $rooms phòng đã đo · $issues lỗi bố cục.',
      bullets: [
        ptChargeLine(e),
        if (house.analysis.birthDateText == null)
          'Chưa khai ngày sinh: bài sẽ không xét hợp tuổi.',
        'Bài có thể mất đến một phút mới xong.',
      ],
      confirmLabel: !e.canAffordNext
          ? 'Nạp thêm Xu'
          : usesCoins
          ? 'Tư vấn · ${ptCoinText(e.nextAdviseCost)} Xu'
          : 'Nhận tư vấn',
      coin: usesCoins && e.canAffordNext
          ? HeritageCoinCost(balance: e.coinBalance, cost: e.nextAdviseCost)
          : null,
    );
  }
}

/// Câu nói rõ lượt sắp tới tốn gì, dùng ở bảng xác nhận.
String ptChargeLine(PtEntitlement e) => switch (e.nextChargeSource) {
  PtChargeSource.unlimited => 'Tài khoản của bạn được tư vấn không giới hạn.',
  PtChargeSource.membershipFree =>
    'Dùng 1 lượt miễn phí Hội viên (còn ${e.monthlyFreeRemaining}/'
        '${e.monthlyFreeLimit} lượt tháng này).',
  PtChargeSource.packCredit => 'Dùng 1 lượt Combo (còn ${e.packCredits} lượt).',
  _ when e.canAffordNext =>
    'Trừ ${ptCoinText(e.nextAdviseCost)} Xu. Xu được hoàn tự động nếu dịch vụ '
        'lỗi.',
  _ =>
    'Cần ${ptCoinText(e.nextAdviseCost)} Xu · hiện có '
        '${ptCoinText(e.coinBalance)} Xu · thiếu ${ptCoinText(e.shortfall)} Xu.',
};
