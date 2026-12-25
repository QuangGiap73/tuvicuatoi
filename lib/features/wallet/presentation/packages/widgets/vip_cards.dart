import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../domain/package_view.dart';
import '../../providers/google_play_billing_providers.dart';
import '../../providers/package_providers.dart';

/// Nhãn và hành động của nút mua một gói hội viên.
class _Buy {
  const _Buy({required this.label, required this.onPressed, this.price});
  final String label;
  final VoidCallback? onPressed;

  /// Giá cửa hàng nếu có (thay giá máy chủ).
  final String? price;
}

_Buy _buyOf(WidgetRef ref, MembershipView view, String idleLabel) {
  final purchase = ref.watch(packagePurchaseProvider(view.productId));
  final current = ref.watch(isCurrentMembershipProvider(view.productId));
  final blocked = current ? 'Gói hiện tại' : purchase.blockedLabel;
  return _Buy(
    label: blocked ?? idleLabel,
    price: purchase.storePrice,
    onPressed: blocked != null || view.productId == null
        ? null
        : () => ref
              .read(googlePlayBillingControllerProvider.notifier)
              .purchase(view.productId!),
  );
}

/// Thẻ gỗ gụ của gói nổi bật: nhãn, tên, giá, quyền lợi và nút đăng ký.
class VipFeaturedCard extends ConsumerWidget {
  const VipFeaturedCard({required this.view, super.key});

  final MembershipView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buy = _buyOf(ref, view, 'Đăng ký VIP');
    return HeritageDarkPanel(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (view.badge.isNotEmpty) ...[
            Center(
              child: HeritageCapsButton(
                label: view.badge,
                decorative: true,
                tone: HeritageTone.obsidian,
                size: HeritageCapsSize.pill,
                fontSize: 10,
                horizontalPadding: 16,
                onPressed: null,
              ),
            ),
            const SizedBox(height: 16),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.workspace_premium_outlined,
                color: HeritageColors.goldHighlight,
                size: 22,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    view.name,
                    maxLines: 1,
                    style: HeritageText.serif(
                      size: 19,
                      color: HeritageColors.goldHighlight,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    buy.price ?? view.priceLabel,
                    style: HeritageText.serif(
                      size: 26,
                      color: HeritageColors.onCrimson,
                    ),
                  ),
                  if (view.periodLabel.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(
                        '/ ${view.periodLabel}',
                        style: HeritageText.sans(
                          size: 11,
                          color: HeritageColors.onDarkGold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (view.tagline.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              view.tagline,
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 11,
                height: 1.4,
                color: HeritageColors.onDarkGold,
              ),
            ),
          ],
          if (view.benefits.isNotEmpty) ...[
            const SizedBox(height: 16),
            _BenefitBox(benefits: view.benefits),
          ],
          const SizedBox(height: 18),
          HeritageCapsButton(
            label: buy.label,
            expand: true,
            tone: HeritageTone.crimson,
            leadingWidget:
                defaultTargetPlatform == TargetPlatform.iOS &&
                    buy.onPressed != null
                ? const HeritageIcon(
                    HeritageIcons.apple,
                    color: HeritageColors.onCrimson,
                    size: 15,
                  )
                : null,
            onPressed: buy.onPressed,
          ),
        ],
      ),
    );
  }
}

class _BenefitBox extends StatelessWidget {
  const _BenefitBox({required this.benefits});

  final List<String> benefits;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0x33000000),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0x80C9A35B)),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      child: Column(
        children: [
          for (final text in benefits)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.check_circle_outline,
                      size: 18,
                      color: HeritageColors.goldHighlight,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text,
                      style: HeritageText.sans(
                        size: 11,
                        height: 1.4,
                        color: HeritageColors.onCrimson,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

/// Thẻ lụa ngà cho gói thường: tên, giá, ghi chú và nút "Chọn".
class VipBasicCard extends ConsumerWidget {
  const VipBasicCard({required this.view, super.key});

  final MembershipView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buy = _buyOf(ref, view, 'Chọn');
    final price = buy.price ?? view.priceLabel;
    return RepaintBoundary(
      child: HeritageFrame(
        fillWidth: true,
        padding: const EdgeInsets.fromLTRB(22, 20, 18, 20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    view.name,
                    style: HeritageText.serif(
                      size: 15,
                      color: HeritageColors.crimson,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    view.periodLabel.isEmpty
                        ? price
                        : '$price / ${view.periodLabel}',
                    style: HeritageText.sans(size: 11, weight: 600),
                  ),
                  if (view.tagline.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      view.tagline,
                      style: HeritageText.sans(
                        size: 10.5,
                        height: 1.4,
                        color: HeritageColors.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            // Nhãn dài ("Chưa khả dụng", "Gói hiện tại") bị cắt thay vì ép
            // phần mô tả bên trái về chiều ngang âm trên máy hẹp.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 124),
              child: HeritageCapsButton(
                label: buy.label,
                tone: HeritageTone.crimson,
                size: HeritageCapsSize.pill,
                fontSize: 11,
                horizontalPadding: 14,
                onPressed: buy.onPressed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
