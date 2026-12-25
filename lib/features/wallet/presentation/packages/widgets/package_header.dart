import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../home/domain/home_greeting.dart';
import '../../providers/package_providers.dart';
import '../../providers/top_up_providers.dart';
import '../../state/top_up_state.dart';

/// Viên số dư ở góc phải thanh tiêu đề; ẩn khi chưa biết số dư.
class PackageBalancePill extends ConsumerWidget {
  const PackageBalancePill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(packagesBalanceProvider);
    if (balance == null) return const SizedBox.shrink();
    return HeritageCapsButton(
      label: '${formatCoins(balance)} Xu',
      decorative: true,
      tone: HeritageTone.gold,
      size: HeritageCapsSize.pill,
      fontSize: 11,
      horizontalPadding: 12,
      leadingWidget: const HeritageIcon(
        HeritageIcons.coin,
        color: HeritageColors.onGold,
        size: 14,
      ),
      onPressed: null,
    );
  }
}

/// Hai tab "Gói Hội Viên VIP" / "Nạp Xu Lẻ": tab đang chọn đỏ son, tab kia
/// vàng. Chỉ theo dõi tab hiện tại.
class PackageTabs extends ConsumerWidget {
  const PackageTabs({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(topUpTabProvider);
    final notifier = ref.read(topUpControllerProvider.notifier);
    Widget tab(TopUpTab value, String label, {required bool crown}) {
      final selected = value == current;
      final color = selected ? HeritageColors.onCrimson : HeritageColors.onGold;
      return Expanded(
        child: Semantics(
          selected: selected,
          child: HeritageCapsButton(
            label: label,
            expand: true,
            size: HeritageCapsSize.pill,
            fontSize: 11,
            horizontalPadding: 10,
            tone: selected ? HeritageTone.crimson : HeritageTone.gold,
            leading: crown ? Icons.workspace_premium_outlined : null,
            leadingWidget: crown
                ? null
                : HeritageIcon(HeritageIcons.coin, color: color, size: 14),
            onPressed: () => notifier.selectTab(value),
          ),
        ),
      );
    }

    return RepaintBoundary(
      child: Row(
        children: [
          tab(TopUpTab.membership, 'Gói Hội Viên VIP', crown: true),
          const SizedBox(width: 8),
          tab(TopUpTab.coins, 'Nạp Xu Lẻ', crown: false),
        ],
      ),
    );
  }
}
