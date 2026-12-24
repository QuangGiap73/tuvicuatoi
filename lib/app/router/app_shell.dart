import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/heritage_tokens.dart';
import '../../core/widgets/heritage/heritage_tab_bar.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/login_required_dialog.dart';
import '../../features/wallet/presentation/providers/wallet_route_activity_provider.dart';
import 'app_router.dart';
import 'auth_route_policy.dart';
import 'branch_navigation_history.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late final BranchNavigationHistory _history;
  var _lastObservedIndex = 0;
  int? _restoringIndex;

  /// 4 tab đáy của thiết kế v15 (TAB-01 → TAB-04). Thứ tự khớp với các nhánh
  /// của `StatefulShellRoute` trong router.
  static const _items = [
    HeritageTabItem(
      label: 'Trang Chủ',
      iconAsset: 'assets/images/heritage/icons/tab_pavilion.svg',
    ),
    HeritageTabItem(
      label: 'Lịch Ngày',
      iconAsset: 'assets/images/heritage/icons/tab_celestial.svg',
    ),
    HeritageTabItem(
      label: 'Sổ & AI',
      iconAsset: 'assets/images/heritage/icons/tab_destiny.svg',
    ),
    HeritageTabItem(
      label: 'Ví & Tôi',
      iconAsset: 'assets/images/heritage/icons/tab_seal.svg',
    ),
  ];

  static const _walletTab = 3;

  /// Chỉ màn gốc của mỗi tab mới có thanh tab; các màn chi tiết ẩn thanh để
  /// nhường chỗ (quy tắc Bottom Bar của thiết kế).
  static const _tabRoots = {
    AppRoute.home,
    AppRoute.dailyFortune,
    AppRoute.horoscope,
    AppRoute.wallet,
  };

  @override
  void initState() {
    super.initState();
    _lastObservedIndex = widget.navigationShell.currentIndex;
    _history = BranchNavigationHistory(initialIndex: _lastObservedIndex);
  }

  void _observeBranchChange() {
    final current = widget.navigationShell.currentIndex;
    if (current == _lastObservedIndex) return;
    if (_restoringIndex == current) {
      _restoringIndex = null;
    } else {
      _history.visit(current);
    }
    _lastObservedIndex = current;
  }

  bool get _currentBranchCanPop =>
      appBranchNavigatorKeys[widget.navigationShell.currentIndex].currentState
          ?.canPop() ==
      true;

  void _goBackAcrossBranches() {
    final previous = _history.goBack();
    if (previous == null) return;
    _restoringIndex = previous;
    _lastObservedIndex = previous;
    widget.navigationShell.goBranch(previous);
  }

  @override
  Widget build(BuildContext context) {
    _observeBranchChange();
    final navigationShell = widget.navigationShell;
    final path = GoRouterState.of(context).uri.path;
    // Ví chỉ cần đồng bộ định kỳ khi người dùng đang xem các màn của ví.
    final walletIsActive =
        navigationShell.currentIndex == _walletTab &&
        (path == AppRoute.wallet || path.startsWith('${AppRoute.wallet}/'));
    final recordedWalletActivity = ref.read(walletRouteActivityProvider);
    if (recordedWalletActivity != walletIsActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(walletRouteActivityProvider.notifier)
            .setActive(walletIsActive);
      });
    }
    final showTabBar =
        _tabRoots.contains(path) &&
        MediaQuery.viewInsetsOf(context).bottom == 0;
    final interceptForBranchHistory =
        !_currentBranchCanPop && _history.canGoBack;
    return PopScope<Object?>(
      canPop: !interceptForBranchHistory,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && interceptForBranchHistory) {
          _goBackAcrossBranches();
        }
      },
      child: Scaffold(
        backgroundColor: HeritageColors.parchmentMid,
        extendBody: true,
        body: navigationShell,
        bottomNavigationBar: showTabBar
            ? HeritageTabBar(
                currentIndex: navigationShell.currentIndex,
                items: _items,
                onTap: _onTabTap,
              )
            : null,
      ),
    );
  }

  Future<void> _onTabTap(int index) async {
    final navigationShell = widget.navigationShell;
    final isAuthenticated =
        ref.read(authControllerProvider).asData?.value != null;
    if (index == _walletTab && !isAuthenticated) {
      final shouldLogin = await showLoginRequiredDialog(
        context,
        icon: Icons.account_balance_wallet_outlined,
        message:
            'Đăng nhập để xem số dư Xu, điểm danh, làm nhiệm vụ, hồ sơ và đồng bộ dữ liệu của bạn.',
      );
      if (shouldLogin == true && mounted) {
        context.push(AuthRoutePolicy.loginLocation(AppRoute.wallet));
      }
      return;
    }
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}
