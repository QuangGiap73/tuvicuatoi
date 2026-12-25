import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/wallet/data/wallet_repository.dart';
import 'package:tuvicuatoi/features/wallet/presentation/transaction_history_controller.dart';
import 'package:tuvicuatoi/features/wallet/presentation/transactions/coin_transactions_page.dart';

import 'transaction_history_controller_test.dart'
    show FakeTransactionRepository, fakePage;

/// Đếm số lần mỗi widget bị dựng lại trong lúc chạy [action].
Future<Map<String, int>> _rebuilds(Future<void> Function() action) async {
  final counts = <String, int>{};
  final original = debugPrint;
  debugPrint = (message, {wrapWidth}) {
    if (message == null) {
      return;
    }
    final match = RegExp(r'Building (\w+)').firstMatch(message);
    if (match != null) {
      counts.update(match.group(1)!, (c) => c + 1, ifAbsent: () => 1);
    }
  };
  debugPrintRebuildDirtyWidgets = true;
  try {
    await action();
  } finally {
    debugPrintRebuildDirtyWidgets = false;
    debugPrint = original;
  }
  return counts;
}

void main() {
  testWidgets(
    'tải thêm một trang chỉ làm danh sách dựng lại, thẻ số dư và nút lọc đứng yên',
    (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 800 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.runAsync(HeritageArt.preload);
      final repo = FakeTransactionRepository(
        (_, offset) async =>
            offset == 0 ? fakePage(30, hasMore: true) : fakePage(30, start: 30),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            walletRepositoryProvider.overrideWithValue(repo),
            authSessionUserIdProvider.overrideWithValue('u1'),
          ],
          child: const MaterialApp(home: CoinTransactionsPage()),
        ),
      );
      await tester.pump();
      await tester.pump();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(CoinTransactionsPage)),
      );

      final counts = await _rebuilds(() async {
        await container
            .read(transactionHistoryControllerProvider.notifier)
            .loadMore();
        await tester.pump();
        await tester.pump();
      });

      expect(repo.calls.map((c) => c.offset), [0, 30]);
      expect(counts['TransactionBalanceCard'], isNull);
      expect(counts['TransactionFilterPills'], isNull);
      expect(counts['CoinTransactionsPage'], isNull);
      // Chỉ phần danh sách (và chân danh sách) được dựng lại.
      expect(counts['_Rows'], 1);
      // Chỉ các dòng đang hiện trên màn hình (không phải cả 60 dòng) bị dựng lại.
      expect(counts['TransactionTile'], lessThan(15));
    },
  );

  testWidgets('đổi bộ lọc không dựng lại thẻ số dư khi số liệu không đổi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 2, 800 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.runAsync(HeritageArt.preload);
    final repo = FakeTransactionRepository((_, _) async => fakePage(3));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          walletRepositoryProvider.overrideWithValue(repo),
          authSessionUserIdProvider.overrideWithValue('u1'),
        ],
        child: const MaterialApp(home: CoinTransactionsPage()),
      ),
    );
    await tester.pump();
    await tester.pump();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CoinTransactionsPage)),
    );
    // Số liệu giữa các bộ lọc giống nhau (cùng một trang giả).
    await container
        .read(transactionHistoryControllerProvider.notifier)
        .selectFilter(TransactionFilter.topup);
    await tester.pump();
    await tester.pump();

    final counts = await _rebuilds(() async {
      await container
          .read(transactionHistoryControllerProvider.notifier)
          .selectFilter(TransactionFilter.all);
      await tester.pump();
      await tester.pump();
    });

    expect(counts['TransactionBalanceCard'], isNull);
    expect(counts['TransactionFilterPills'], 1);
  });
}
