import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_router.dart';
import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../../unlock/presentation/widgets/unlock_balance_bar.dart';
import '../../../state/palm_unlock_state.dart';
import '../../providers/palm_unlock_provider.dart';
import 'palm_coupon_box.dart';
import 'palm_price_lines.dart';
import 'palm_product_card.dart';

/// Mở bảng mở khóa 16 hồi; trả `true` khi lần quét đã được mở khóa.
Future<bool> showPalmUnlockSheet(BuildContext context, String scanId) async =>
    await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PalmUnlockSheet(scanId: scanId),
    ) ??
    false;

class PalmUnlockSheet extends ConsumerWidget {
  const PalmUnlockSheet({required this.scanId, super.key});

  final String scanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = palmUnlockProvider(scanId);
    // Xong thì đóng bảng (trừ khi còn lời nhắn cần người dùng đọc).
    ref.listen(provider.select((s) => (s.phase, s.message)), (_, next) {
      if (next.$1 == PalmUnlockPhase.done && next.$2 == null) {
        Navigator.of(context).pop(true);
      }
    });
    final paying = ref.watch(
      provider.select((s) => s.phase == PalmUnlockPhase.paying),
    );
    // Bàn phím (nhập mã ưu đãi) đẩy bảng lên và thu chiều cao nội dung lại.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final height = MediaQuery.sizeOf(context).height - keyboard;
    return PopScope(
      // Đang trừ Xu thì không cho đóng giữa chừng.
      canPop: !paying,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: HeritageSheetFrame(
          title: 'Mở Khóa Trọn Bộ 16 Hồi',
          onClose: paying ? () {} : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: height * .72),
            child: SingleChildScrollView(child: _Body(scanId: scanId)),
          ),
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.scanId});

  final String scanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = palmUnlockProvider(scanId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    switch (state.phase) {
      case PalmUnlockPhase.loading:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 36),
          child: Center(
            child: CircularProgressIndicator(color: HeritageColors.crimson),
          ),
        );
      case PalmUnlockPhase.failed:
        return _Notice(
          message: state.message ?? '',
          action: 'Thử lại',
          onAction: controller.load,
        );
      case PalmUnlockPhase.done:
        return _Notice(
          message: state.message ?? '',
          action: 'Đóng',
          onAction: () => Navigator.of(context).pop(true),
        );
      case PalmUnlockPhase.ready:
      case PalmUnlockPhase.paying:
        break;
    }
    final paying = state.phase == PalmUnlockPhase.paying;
    final quote = state.quote;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final product in state.products)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PalmProductCard(
              product: product,
              selected: product.skuCode == state.selectedSku,
              selectable: state.products.length > 1 && !paying,
              onTap: () => controller.select(product.skuCode),
            ),
          ),
        const _Footnote(),
        const SizedBox(height: 12),
        PalmCouponBox(scanId: scanId),
        const SizedBox(height: 12),
        if (quote != null) PalmPriceLines(quote: quote),
        if (quote != null)
          UnlockBalanceBar(
            balance: quote.balance,
            balanceAfter: quote.balanceAfter,
          )
        else if (state.quoting)
          const _Quoting(),
        if (state.message != null) ...[
          const SizedBox(height: 10),
          Text(
            state.message!,
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 11.5,
              color: HeritageColors.crimson,
              height: 1.45,
            ),
          ),
        ],
        const SizedBox(height: 14),
        _Cta(state: state, paying: paying, scanId: scanId),
      ],
    );
  }
}

class _Cta extends ConsumerWidget {
  const _Cta({required this.state, required this.paying, required this.scanId});

  final PalmUnlockState state;
  final bool paying;
  final String scanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(palmUnlockProvider(scanId).notifier);
    final quote = state.quote;
    if (quote == null) {
      // Chưa có báo giá: đang lấy, hoặc lấy lỗi thì cho thử lại.
      return HeritageCapsButton(
        label: state.quoting ? 'Đang báo giá…' : 'Thử báo giá lại',
        expand: true,
        onPressed: state.quoting ? null : controller.retryQuote,
      );
    }
    if (!quote.canAfford) {
      return HeritageCapsButton(
        label: 'Nạp thêm Xu',
        expand: true,
        onPressed: () {
          Navigator.of(context).pop(false);
          context.push(AppRoute.coinPackages);
        },
      );
    }
    return HeritageCapsButton(
      label: paying
          ? 'Đang mở khóa…'
          : quote.totalCoins == 0
          ? 'Mở khóa miễn phí'
          : 'Mở khóa · ${coinText(quote.totalCoins)} Xu',
      expand: true,
      onPressed: state.canPay ? controller.pay : null,
    );
  }
}

class _Footnote extends StatelessWidget {
  const _Footnote();

  @override
  Widget build(BuildContext context) => Text(
    'Trả một lần cho lần quét này. Các quyền lợi kèm theo (giọng đọc AI, '
    'PDF, khung avatar) sẽ dùng được khi tính năng ra mắt trên ứng dụng.',
    textAlign: TextAlign.center,
    style: HeritageText.sans(
      size: 10.5,
      color: HeritageColors.inkMuted,
      height: 1.45,
    ),
  );
}

class _Quoting extends StatelessWidget {
  const _Quoting();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 10),
    child: Center(
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: HeritageColors.crimson,
        ),
      ),
    ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.message,
    required this.action,
    required this.onAction,
  });

  final String message;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        message,
        textAlign: TextAlign.center,
        style: HeritageText.sans(
          size: 12.5,
          color: HeritageColors.inkLabel,
          height: 1.5,
        ),
      ),
      const SizedBox(height: 16),
      HeritageCapsButton(label: action, expand: true, onPressed: onAction),
    ],
  );
}
