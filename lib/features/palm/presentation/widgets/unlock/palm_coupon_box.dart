import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../domain/palm_coupon.dart';
import '../../providers/palm_unlock_provider.dart';
import 'palm_coupon_chips.dart';
import 'palm_product_card.dart';

const palmDiscountGreen = Color(0xFF1E6B3C);

OutlineInputBorder _border(Color color, {double width = 1}) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color, width: width),
    );

/// Ô mã ưu đãi của bảng mở khóa: nhập mã, gợi ý mã của tài khoản, hoặc dòng
/// "đã áp mã" khi máy chủ xác nhận giảm giá. Tất cả giá do máy chủ tính.
class PalmCouponBox extends ConsumerStatefulWidget {
  const PalmCouponBox({required this.scanId, super.key});

  final String scanId;

  @override
  ConsumerState<PalmCouponBox> createState() => _PalmCouponBoxState();
}

class _PalmCouponBoxState extends ConsumerState<PalmCouponBox> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit([String? code]) {
    final value = code ?? _text.text;
    if (code != null) _text.text = code;
    FocusScope.of(context).unfocus();
    ref.read(palmUnlockProvider(widget.scanId).notifier).applyCoupon(value);
  }

  @override
  Widget build(BuildContext context) {
    final provider = palmUnlockProvider(widget.scanId);
    final applied = ref.watch(provider.select((s) => s.couponCode));
    final busy = ref.watch(provider.select((s) => s.couponBusy));
    final editable = ref.watch(provider.select((s) => s.canEditCoupon));
    final message = ref.watch(provider.select((s) => s.couponMessage));
    final vouchers = ref.watch(provider.select((s) => s.vouchers));
    final discount = ref.watch(
      provider.select((s) => s.quote?.discountCoins ?? 0),
    );
    final subtotal = ref.watch(
      provider.select((s) => s.quote?.subtotalCoins ?? s.selected?.coinCost),
    );
    final controller = ref.read(provider.notifier);

    if (applied != null) {
      return _AppliedRow(
        code: applied,
        discount: discount,
        onClear: editable ? controller.removeCoupon : null,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Icon(
              Icons.confirmation_number_outlined,
              size: 16,
              color: HeritageColors.bronze,
            ),
            const SizedBox(width: 6),
            Expanded(
              // Con trỏ nhấp nháy vẽ lại 2 lần/giây: cô lập khỏi phần còn lại.
              child: RepaintBoundary(
                child: TextField(
                  controller: _text,
                  enabled: editable,
                  maxLength: palmCouponMaxLength,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  autocorrect: false,
                  enableSuggestions: false,
                  onSubmitted: (_) => _submit(),
                  style: HeritageText.sans(
                    size: 12,
                    weight: 600,
                    color: HeritageColors.ink,
                  ),
                  cursorColor: HeritageColors.crimson,
                  decoration: InputDecoration(
                    isDense: true,
                    counterText: '',
                    filled: true,
                    fillColor: HeritageColors.silkIvory,
                    hintText: 'Nhập mã ưu đãi',
                    hintStyle: HeritageText.sans(
                      size: 12,
                      weight: 400,
                      color: HeritageColors.inkMuted,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: _border(HeritageColors.gold),
                    enabledBorder: _border(HeritageColors.gold),
                    disabledBorder: _border(const Color(0x66C9A35B)),
                    focusedBorder: _border(HeritageColors.crimson, width: 1.4),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            if (busy)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: HeritageColors.crimson,
                ),
              )
            else
              HeritageCapsButton(
                label: 'Áp dụng',
                size: HeritageCapsSize.pill,
                tone: HeritageTone.gold,
                fontSize: 11,
                horizontalPadding: 14,
                onPressed: editable ? _submit : null,
              ),
          ],
        ),
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 22),
            child: Text(
              message,
              style: HeritageText.sans(
                size: 11,
                weight: 500,
                color: HeritageColors.crimson,
                height: 1.4,
              ),
            ),
          ),
        if (vouchers.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: PalmCouponChips(
              vouchers: vouchers,
              subtotalCoins: subtotal ?? 0,
              onPick: editable ? _submit : null,
            ),
          ),
      ],
    );
  }
}

class _AppliedRow extends StatelessWidget {
  const _AppliedRow({
    required this.code,
    required this.discount,
    required this.onClear,
  });

  final String code;
  final int discount;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: palmDiscountGreen.withValues(alpha: .08),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: palmDiscountGreen.withValues(alpha: .45)),
    ),
    child: Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 16,
            color: palmDiscountGreen,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Đã áp mã $code',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HeritageText.sans(
                size: 12,
                weight: 600,
                color: palmDiscountGreen,
              ),
            ),
          ),
          if (discount > 0)
            Text(
              '−${coinText(discount)} Xu',
              style: HeritageText.sans(
                size: 12,
                weight: 700,
                color: palmDiscountGreen,
              ),
            ),
          Semantics(
            button: true,
            label: 'Bỏ mã ưu đãi',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onClear,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: onClear == null
                      ? HeritageColors.inkMuted.withValues(alpha: .4)
                      : HeritageColors.inkMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
