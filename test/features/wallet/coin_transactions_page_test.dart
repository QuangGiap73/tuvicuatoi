import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/wallet/data/wallet_repository.dart';
import 'package:tuvicuatoi/features/wallet/domain/wallet_models.dart';
import 'package:tuvicuatoi/features/wallet/presentation/transactions/coin_transactions_page.dart';

import 'transaction_history_controller_test.dart'
    show FakeTransactionRepository, fakePage;

CoinTransactionPage _mixedPage() => CoinTransactionPage(
  items: [
    CoinTransaction(
      id: 'ios-286595',
      amount: 500,
      description: 'Nạp Xu · Gói Rương Tài Lộc',
      typeDisplay: 'Nạp Xu',
      type: 'TOPUP',
      createdAt: DateTime(2026, 12, 15, 18, 43),
    ),
    CoinTransaction(
      id: 'ord-941208',
      amount: -100,
      description: 'Mở khóa Cung Tài Bạch (2 chế độ)',
      typeDisplay: '',
      type: 'READING',
      createdAt: DateTime(2026, 12, 15, 9, 56),
    ),
  ],
  total: 2,
  hasMore: false,
  balance: 250,
  totalEarned: 600,
  totalSpent: 350,
);

late FakeTransactionRepository _repo;
late GoRouter _router;

Future<void> _pump(
  WidgetTester tester,
  Future<CoinTransactionPage> Function(String filter, int offset) handler, {
  double width = 390,
}) async {
  tester.view.physicalSize = Size(width * 2, 800 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _repo = FakeTransactionRepository(handler);
  _router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const CoinTransactionsPage()),
      GoRoute(
        path: AppRoute.coinPackages,
        builder: (_, _) => const Scaffold(body: Text('trang nạp Xu')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        walletRepositoryProvider.overrideWithValue(_repo),
        authSessionUserIdProvider.overrideWithValue('u1'),
      ],
      child: MaterialApp.router(routerConfig: _router),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('hiện số dư, tổng nhận/dùng và các dòng giao dịch', (
    tester,
  ) async {
    await _pump(tester, (_, _) async => _mixedPage());

    expect(find.text('250 Xu'), findsOneWidget);
    expect(find.textContaining('+600 Xu', findRichText: true), findsOneWidget);
    expect(find.textContaining('-350 Xu', findRichText: true), findsOneWidget);
    expect(find.text('Nạp Xu · Gói Rương Tài Lộc'), findsOneWidget);
    expect(find.text('+500 Xu'), findsOneWidget);
    expect(find.text('Mở khóa Cung Tài Bạch (2 chế độ)'), findsOneWidget);
    expect(find.text('-100 Xu'), findsOneWidget);
    expect(find.textContaining('15/12/2026 · 18:43'), findsOneWidget);
    expect(find.text('SỔ NHẬT KÝ GIAO DỊCH'), findsOneWidget);
  });

  testWidgets(
    'đang tải lần đầu hiện khung xương, không có vòng xoay toàn màn hình',
    (tester) async {
      final gate = Completer<CoinTransactionPage>();
      await _pump(tester, (_, _) => gate.future);

      expect(find.bySemanticsLabel('Đang tải giao dịch'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      gate.complete(_mixedPage());
      await tester.pump();
      await tester.pump();
      expect(find.bySemanticsLabel('Đang tải giao dịch'), findsNothing);
    },
  );

  testWidgets('đổi bộ lọc gọi đúng tham số và hiện kết quả của bộ lọc', (
    tester,
  ) async {
    await _pump(tester, (filter, _) async {
      return switch (filter) {
        'TOPUP' => fakePage(1, prefix: 'nap', amount: 500),
        'MINUS' => fakePage(1, prefix: 'chi'),
        _ => _mixedPage(),
      };
    });

    await tester.tap(find.text('Nạp Xu').first);
    await tester.pump();
    await tester.pump();
    expect(find.text('Giao dịch nap0'), findsOneWidget);
    expect(find.text('Mở khóa Cung Tài Bạch (2 chế độ)'), findsNothing);

    await tester.tap(find.text('Chi tiêu Xu'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Giao dịch chi0'), findsOneWidget);
    expect(_repo.calls.map((c) => c.filter), ['ALL', 'TOPUP', 'MINUS']);

    await tester.tap(find.text('Tất cả'));
    await tester.pump();
    expect(find.text('Nạp Xu · Gói Rương Tài Lộc'), findsOneWidget);
    // Quay lại bộ lọc đã tải: hiện ngay, không gọi thêm.
    expect(_repo.calls, hasLength(3));
  });

  testWidgets('rỗng: báo theo bộ lọc', (tester) async {
    await _pump(tester, (_, _) async => fakePage(0));
    expect(find.text('Bạn chưa có giao dịch Xu nào.'), findsOneWidget);

    await tester.tap(find.text('Nạp Xu').first);
    await tester.pump();
    await tester.pump();
    expect(find.text('Bạn chưa nạp Xu lần nào.'), findsOneWidget);
  });

  testWidgets('lỗi lần đầu: hiện lỗi, "Thử lại" tải lại được', (tester) async {
    var fail = true;
    await _pump(tester, (_, _) async {
      if (fail) throw const WalletException('Không thể kết nối máy chủ.');
      return _mixedPage();
    });
    expect(find.text('Không thể kết nối máy chủ.'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Thử lại'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Không thể kết nối máy chủ.'), findsNothing);
    expect(find.text('250 Xu'), findsOneWidget);
  });

  testWidgets('cuộn gần cuối tự tải trang tiếp theo, một lần', (tester) async {
    await _pump(
      tester,
      (_, offset) async =>
          offset == 0 ? fakePage(30, hasMore: true) : fakePage(5, start: 30),
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -6000));
    await tester.pump();
    await tester.pump();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -6000));
    await tester.pump();
    await tester.pump();

    expect(_repo.calls.map((c) => c.offset), [0, 30]);
    expect(find.text('Giao dịch tx34'), findsOneWidget);
  });

  testWidgets('"+ Nạp Xu" mở danh sách gói Xu', (tester) async {
    await _pump(tester, (_, _) async => _mixedPage());

    await tester.tap(find.text('+ Nạp Xu'));
    await tester.pumpAndSettle();

    expect(find.text('trang nạp Xu'), findsOneWidget);
  });

  for (final width in [288.0, 360.0]) {
    testWidgets('không tràn ở ${width.toInt()}dp', (tester) async {
      await _pump(tester, (_, _) async => _mixedPage(), width: width);
      expect(tester.takeException(), isNull);
    });
  }
}
