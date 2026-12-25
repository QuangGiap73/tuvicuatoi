import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../../core/widgets/heritage/heritage_seal.dart';
import '../../../../../core/widgets/heritage/heritage_snack.dart';
import '../../../domain/package_view.dart';
import '../../providers/google_play_billing_providers.dart';
import '../../providers/package_providers.dart';

/// Thẻ "Kho Báu Xu Hoàng Gia" đầu tab Nạp Xu Lẻ.
class CoinTreasuryCard extends StatelessWidget {
  const CoinTreasuryCard({super.key});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: HeritageFrame(
      fillWidth: true,
      padding: const EdgeInsets.fromLTRB(22, 18, 18, 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kho Báu Xu Hoàng Gia',
                  style: HeritageText.serif(
                    size: 15,
                    color: HeritageColors.crimson,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Xu không hết hạn · Đồng bộ tức thì giữa Web & Mobile App',
                  style: HeritageText.sans(
                    size: 11,
                    height: 1.4,
                    color: HeritageColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const HeritageSeal(icon: HeritageIcons.coin, size: 48, iconSize: 22),
        ],
      ),
    ),
  );
}

/// Lưới gói Xu 2 cột. Số gói ít (4–6) nên dựng thẳng theo hàng, mỗi hàng
/// cao bằng thẻ cao nhất.
class CoinPackageGrid extends StatelessWidget {
  const CoinPackageGrid({required this.packages, super.key});

  final List<CoinPackageView> packages;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < packages.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 10));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: CoinPackageCard(view: packages[i])),
              const SizedBox(width: 10),
              Expanded(
                child: i + 1 < packages.length
                    ? CoinPackageCard(view: packages[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

/// Một gói Xu: tranh, tên, số Xu, giá và nhãn. Cả thẻ bấm được để mua; khi
/// không mua được thì mờ đi và nhãn đổi thành lý do.
class CoinPackageCard extends ConsumerWidget {
  const CoinPackageCard({required this.view, super.key});

  final CoinPackageView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final purchase = ref.watch(packagePurchaseProvider(view.productId));
    final tag = purchase.busy ? 'Đang xử lý…' : view.tag;
    return RepaintBoundary(
      child: Semantics(
        button: true,
        enabled: purchase.available && !purchase.busy,
        label: '${view.name}, ${view.coinsLabel}',
        child: Opacity(
          opacity: purchase.available || purchase.busy ? 1 : .6,
          child: Stack(
            children: [
              HeritageFrame(
                fillWidth: true,
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                onTap: purchase.busy
                    ? null
                    : purchase.available
                    ? () => ref
                          .read(googlePlayBillingControllerProvider.notifier)
                          .purchase(view.productId!)
                    : () => showHeritageSnack(
                        context,
                        'Gói này chưa khả dụng trên cửa hàng ứng dụng.',
                      ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Image.asset(
                        view.art,
                        height: 92,
                        fit: BoxFit.contain,
                        cacheHeight: 280,
                        filterQuality: FilterQuality.low,
                        excludeFromSemantics: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      view.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.sans(size: 11, weight: 600),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const HeritageIcon(
                          HeritageIcons.coin,
                          color: HeritageColors.crimson,
                          size: 15,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              view.coinsLabel,
                              maxLines: 1,
                              style: HeritageText.serif(
                                size: 15.5,
                                color: HeritageColors.crimson,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Divider(height: 18, color: Color(0x55C9A35B)),
                    // Giá rồi đến nhãn, xếp dọc: ở cỡ chữ êm mắt hai thứ không vừa một hàng
                    // trong thẻ nửa màn hình, và xếp dọc thì mọi thẻ cao bằng nhau.
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          purchase.storePrice ?? view.priceLabel,
                          maxLines: 1,
                          style: HeritageText.sans(size: 11.5, weight: 700),
                        ),
                        if (tag.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          _TagPill(label: tag),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (view.bonusLabel != null)
                Positioned(
                  top: 10,
                  right: 10,
                  child: _BonusBadge(label: view.bonusLabel!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: HeritageColors.goldHighlight.withValues(alpha: .55),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: HeritageColors.gold),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: HeritageText.sans(
          size: 10,
          weight: 700,
          color: HeritageColors.onGold,
        ),
      ),
    ),
  );
}

class _BonusBadge extends StatelessWidget {
  const _BonusBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: HeritageColors.crimson,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: HeritageColors.gold),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      child: Text(
        label,
        style: HeritageText.sans(
          size: 10,
          weight: 700,
          color: HeritageColors.onCrimson,
        ),
      ),
    ),
  );
}
