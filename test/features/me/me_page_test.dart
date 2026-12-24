import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/me/presentation/me_page.dart';
import 'package:tuvicuatoi/features/wallet/data/wallet_repository.dart';

import '../daily_fortune/daily_page_harness.dart';

class _Auth extends FakeAuth {
  _Auth(super.session);
  static int logouts = 0;

  @override
  Future<void> logout() async => logouts++;
}

AuthSession _session({bool premium = false}) => AuthSession(
  token: 't',
  user: AuthUser(
    id: 'u1',
    email: 'tung@tuvicuatoi.com',
    fullName: 'Nguyễn Hoàng Tùng',
    coinBalance: 90,
    isPremium: premium,
    role: 'member',
    authProvider: 'credentials',
  ),
);

List<Override> _overrides({AuthSession? session}) => [
  authControllerProvider.overrideWith(() => _Auth(session)),
  walletRepositoryProvider.overrideWithValue(FakeWalletRepository()),
];

GoRouter _router() => GoRouter(
  initialLocation: AppRoute.wallet,
  routes: [
    GoRoute(
      path: AppRoute.wallet,
      // Ở app thật, Scaffold của AppShell chứa SnackBar.
      builder: (_, _) => const Scaffold(body: MePage()),
    ),
    GoRoute(
      path: '/:rest(.*)',
      builder: (_, state) => Text('DEST:${state.uri.path}'),
    ),
  ],
);

Future<GoRouter> _pump(
  WidgetTester tester, {
  AuthSession? session,
  Size size = const Size(390, 1500),
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  final router = _router();
  await tester.pumpWidget(
    ProviderScope(
      overrides: _overrides(session: session),
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return router;
}

Future<void> _end(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox()); // dừng hoa rơi

void main() {
  testWidgets('đã đăng nhập: thẻ tài khoản, số dư ví và 3 nhóm menu', (
    tester,
  ) async {
    await _pump(tester, session: _session());
    expect(find.text('Nguyễn Hoàng Tùng'), findsOneWidget);
    expect(find.text('tung@tuvicuatoi.com'), findsOneWidget);
    expect(find.text('Thành Viên'), findsOneWidget);
    // Số dư lấy từ ví (250), ưu tiên hơn số 90 trong phiên đăng nhập.
    expect(find.text('250 Xu'), findsOneWidget);
    expect(find.text('Nạp Xu / VIP'), findsOneWidget);
    expect(find.text('Kiếm Xu'), findsOneWidget);
    expect(find.text('TÀI SẢN & HỒ SƠ BẢN MỆNH'), findsOneWidget);
    expect(find.text('HỆ THỐNG, CỔ THƯ & BẢO MẬT'), findsOneWidget);
    expect(find.text('HỖ TRỢ & PHÁP LÝ'), findsOneWidget);
    expect(find.text('Đăng xuất'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('hội viên: nhãn Hội Viên Cao Cấp', (tester) async {
    await _pump(tester, session: _session(premium: true));
    expect(find.text('Hội Viên Cao Cấp'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('khách: thẻ mời đăng nhập/đăng ký, không có ví hay đăng xuất', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Đăng nhập'), findsOneWidget);
    expect(find.text('Đăng ký'), findsOneWidget);
    expect(find.text('Nạp Xu / VIP'), findsNothing);
    expect(find.text('Đăng xuất'), findsNothing);
    await _end(tester);
  });

  testWidgets('các nút mở đúng màn', (tester) async {
    final router = await _pump(tester, session: _session());
    Future<void> tapAndExpect(String label, String location) async {
      await tester.tap(find.text(label).first);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('DEST:$location'), findsOneWidget, reason: label);
      router.pop();
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tapAndExpect('Nạp Xu / VIP', AppRoute.coinPackages);
    await tapAndExpect('Kiếm Xu', AppRoute.earnCoins);
    await tapAndExpect('Biên lai', AppRoute.coinTransactions);
    await tapAndExpect('Hồ Sơ Bản Mệnh', AppRoute.personalProfile);
    await tapAndExpect('Lịch Sử Giao Dịch Xu', AppRoute.coinTransactions);
    await tapAndExpect('Đơn Thanh Toán', AppRoute.paymentOrders);
    await tapAndExpect('Mật Khẩu & Bảo Mật', AppRoute.accountSettings);
    await tapAndExpect('Cài Đặt Ứng Dụng', AppRoute.appSettings);
    await tapAndExpect('Thư Viện Cổ Thư & Cẩm Nang', AppRoute.articles);
    await tapAndExpect('Hỗ Trợ CSKH & FAQ', AppRoute.customerSupport);
    await _end(tester);
  });

  testWidgets('mục chưa có màn: báo sắp ra mắt, không rời trang', (
    tester,
  ) async {
    await _pump(tester, session: _session());
    await tester.tap(find.text('Túi Gấm Ưu Đãi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Túi Gấm Ưu Đãi sẽ ra mắt'), findsOneWidget);
    expect(find.text('Nguyễn Hoàng Tùng'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('đăng xuất gọi controller đăng nhập', (tester) async {
    _Auth.logouts = 0;
    await _pump(tester, session: _session());
    await tester.ensureVisible(find.text('Đăng xuất'));
    await tester.tap(find.text('Đăng xuất'));
    await tester.pump();
    expect(_Auth.logouts, 1);
    await _end(tester);
  });
}
