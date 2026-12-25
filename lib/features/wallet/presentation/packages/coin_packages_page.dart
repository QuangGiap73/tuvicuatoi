import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../providers/google_play_billing_providers.dart';
import '../providers/package_providers.dart';
import '../providers/top_up_providers.dart';
import '../state/top_up_state.dart';
import 'widgets/coin_cards.dart';
import 'widgets/package_footer.dart';
import 'widgets/package_header.dart';
import 'widgets/package_states.dart';
import 'widgets/vip_cards.dart';

/// SH-01 Bảng Giá Hội Viên VIP & Nạp Xu.
///
/// Trang chỉ ghép khối. Phần mua hàng (Google Play / App Store) vẫn do
/// `GooglePlayBillingController` xử lý; trang này chỉ vẽ lại giao diện và
/// gọi `purchase(productId)`. Mỗi thẻ chỉ theo dõi đúng sản phẩm của nó nên
/// một giao dịch đang chạy không làm dựng lại cả danh sách.
class CoinPackagesPage extends ConsumerStatefulWidget {
  const CoinPackagesPage({this.initialTab = TopUpTab.coins, super.key});

  final TopUpTab initialTab;

  @override
  ConsumerState<CoinPackagesPage> createState() => _CoinPackagesPageState();
}

class _CoinPackagesPageState extends ConsumerState<CoinPackagesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = ref.read(topUpControllerProvider.notifier)
        ..selectTab(widget.initialTab);
      // Danh sách gói được giữ trong phiên; chỉ tải lại khi đã cũ.
      controller.refreshIfStale();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      googlePlayBillingControllerProvider.select(
        (state) => (state.stage, state.message),
      ),
      (previous, next) {
        final message = next.$2;
        if (message == null || message.isEmpty || previous == next) return;
        showHeritageSnack(context, message);
      },
    );
    return HeritageScaffold(
      title: 'VIP & Nạp Xu',
      trailingReserve: 108,
      onBack: () =>
          context.canPop() ? context.pop() : context.go(AppRoute.wallet),
      trailing: const PackageBalancePill(),
      body: RefreshIndicator(
        color: HeritageColors.crimson,
        onRefresh: ref.read(topUpControllerProvider.notifier).load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                14,
                14,
                14,
                MediaQuery.paddingOf(context).bottom + 28,
              ),
              sliver: const SliverToBoxAdapter(child: _Content()),
            ),
          ],
        ),
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(topUpTabProvider);
    final status = ref.watch(packagesStatusProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PackageTabs(),
        const SizedBox(height: 14),
        switch (status.stage) {
          PackagesStage.loading => const PackageSkeleton(),
          PackagesStage.failed => PackageNotice(
            message: status.error ?? 'Không tải được danh sách gói.',
            onRetry: ref.read(topUpControllerProvider.notifier).load,
          ),
          PackagesStage.ready =>
            tab == TopUpTab.membership
                ? const _MembershipTab()
                : const _CoinsTab(),
        },
        const SizedBox(height: 14),
        const PackageVoucherRow(),
        const SizedBox(height: 14),
        const PackageFooter(),
      ],
    );
  }
}

class _MembershipTab extends ConsumerWidget {
  const _MembershipTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(membershipCatalogProvider);
    final featured = catalog.featured;
    if (featured == null) {
      return const PackageNotice(message: 'Hiện chưa có gói hội viên nào.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VipFeaturedCard(view: featured),
        for (final view in catalog.others) ...[
          const SizedBox(height: 14),
          VipBasicCard(view: view),
        ],
      ],
    );
  }
}

class _CoinsTab extends ConsumerWidget {
  const _CoinsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packages = ref.watch(coinPackageViewsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CoinTreasuryCard(),
        const SizedBox(height: 14),
        if (packages.isEmpty)
          const PackageNotice(message: 'Hiện chưa có gói Xu nào.')
        else
          CoinPackageGrid(packages: packages),
        const FeatureCostCard(),
      ],
    );
  }
}
