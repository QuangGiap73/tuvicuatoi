import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/wallet/data/wallet_repository.dart';
import 'package:tuvicuatoi/features/wallet/domain/wallet_models.dart';
import 'package:tuvicuatoi/features/wallet/presentation/transaction_history_controller.dart';

typedef Handler =
    Future<CoinTransactionPage> Function(String filter, int offset);

class FakeTransactionRepository extends WalletRepository {
  FakeTransactionRepository(this.handler) : super(Dio());

  Handler handler;
  final calls = <({String filter, int offset, int limit})>[];

  @override
  Future<CoinTransactionPage> getTransactions({
    String filter = 'ALL',
    int limit = 30,
    int offset = 0,
    CancelToken? cancelToken,
  }) {
    calls.add((filter: filter, offset: offset, limit: limit));
    return handler(filter, offset);
  }
}

CoinTransactionPage fakePage(
  int count, {
  int start = 0,
  bool hasMore = false,
  String prefix = 'tx',
  int amount = -10,
}) => CoinTransactionPage(
  items: [
    for (var i = start; i < start + count; i++)
      CoinTransaction(
        id: '$prefix$i',
        amount: amount,
        description: 'Giao dịch $prefix$i',
        typeDisplay: '',
        type: 'READING',
        createdAt: DateTime(2026, 12, 15, 10, i % 60),
      ),
  ],
  total: 100,
  hasMore: hasMore,
  balance: 250,
  totalEarned: 600,
  totalSpent: 350,
);

ProviderContainer makeContainer(
  FakeTransactionRepository repo, {
  String? user = 'u1',
}) {
  final container = ProviderContainer(
    overrides: [
      walletRepositoryProvider.overrideWithValue(repo),
      authSessionUserIdProvider.overrideWithValue(user),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  test(
    'tải trang đầu: dòng đã chuẩn bị sẵn, số dư và tổng lấy từ máy chủ',
    () async {
      final repo = FakeTransactionRepository((_, _) async => fakePage(3));
      final container = makeContainer(repo);
      final sub = container.listen(
        transactionHistoryControllerProvider,
        (_, _) {},
      );
      addTearDown(sub.close);

      expect(sub.read().isLoading, isTrue);
      await settle();
      await settle();

      final state = sub.read();
      expect(state.isLoading, isFalse);
      expect(state.rows.map((r) => r.id), ['tx0', 'tx1', 'tx2']);
      expect(state.rows.first.amountLabel, '-10 Xu');
      expect(state.balance, 250);
      expect(state.totalEarned, 600);
      expect(repo.calls.single, (filter: 'ALL', offset: 0, limit: 30));
    },
  );

  test(
    'bộ lọc ánh xạ đúng tham số máy chủ: Nạp Xu → TOPUP, Chi tiêu → MINUS',
    () async {
      final repo = FakeTransactionRepository((_, _) async => fakePage(1));
      final container = makeContainer(repo);
      final sub = container.listen(
        transactionHistoryControllerProvider,
        (_, _) {},
      );
      addTearDown(sub.close);
      await settle();
      await settle();
      final notifier = container.read(
        transactionHistoryControllerProvider.notifier,
      );

      await notifier.selectFilter(TransactionFilter.topup);
      await notifier.selectFilter(TransactionFilter.spend);

      expect(repo.calls.map((c) => c.filter), ['ALL', 'TOPUP', 'MINUS']);
    },
  );

  test(
    'quay lại bộ lọc đã tải thì hiện ngay, không gọi lại khi còn mới',
    () async {
      final repo = FakeTransactionRepository((_, _) async => fakePage(2));
      final container = makeContainer(repo);
      final sub = container.listen(
        transactionHistoryControllerProvider,
        (_, _) {},
      );
      addTearDown(sub.close);
      await settle();
      await settle();
      final notifier = container.read(
        transactionHistoryControllerProvider.notifier,
      );
      await notifier.selectFilter(TransactionFilter.topup);

      await notifier.selectFilter(TransactionFilter.all);

      expect(sub.read().filter, TransactionFilter.all);
      expect(sub.read().rows, hasLength(2));
      expect(sub.read().isLoading, isFalse);
      expect(repo.calls.map((c) => c.filter), ['ALL', 'TOPUP']);
    },
  );

  test(
    'kết quả đến muộn của bộ lọc cũ bị bỏ, không lẫn sang bộ lọc mới',
    () async {
      final slow = Completer<CoinTransactionPage>();
      final repo = FakeTransactionRepository((filter, _) {
        if (filter == 'ALL') return Future.value(fakePage(1, prefix: 'all'));
        if (filter == 'TOPUP') return slow.future;
        return Future.value(fakePage(1, prefix: 'spend'));
      });
      final container = makeContainer(repo);
      final sub = container.listen(
        transactionHistoryControllerProvider,
        (_, _) {},
      );
      addTearDown(sub.close);
      await settle();
      await settle();
      final notifier = container.read(
        transactionHistoryControllerProvider.notifier,
      );

      final topup = notifier.selectFilter(TransactionFilter.topup);
      await notifier.selectFilter(TransactionFilter.spend);
      slow.complete(fakePage(5, prefix: 'topup'));
      await topup;
      await settle();

      expect(sub.read().filter, TransactionFilter.spend);
      expect(sub.read().rows.map((r) => r.id), ['spend0']);
    },
  );

  test('tải thêm nối tiếp đúng offset và dừng khi hết trang', () async {
    final repo = FakeTransactionRepository(
      (_, offset) async =>
          offset == 0 ? fakePage(30, hasMore: true) : fakePage(5, start: 30),
    );
    final container = makeContainer(repo);
    final sub = container.listen(
      transactionHistoryControllerProvider,
      (_, _) {},
    );
    addTearDown(sub.close);
    await settle();
    await settle();
    final notifier = container.read(
      transactionHistoryControllerProvider.notifier,
    );

    await notifier.loadMore();
    await notifier.loadMore();

    expect(sub.read().rows, hasLength(35));
    expect(sub.read().hasMore, isFalse);
    expect(repo.calls.map((c) => c.offset), [0, 30]);
  });

  test('gọi loadMore dồn dập khi đang tải chỉ gửi MỘT yêu cầu', () async {
    final gate = Completer<CoinTransactionPage>();
    final repo = FakeTransactionRepository(
      (_, offset) =>
          offset == 0 ? Future.value(fakePage(30, hasMore: true)) : gate.future,
    );
    final container = makeContainer(repo);
    final sub = container.listen(
      transactionHistoryControllerProvider,
      (_, _) {},
    );
    addTearDown(sub.close);
    await settle();
    await settle();
    final notifier = container.read(
      transactionHistoryControllerProvider.notifier,
    );

    final first = notifier.loadMore();
    await notifier.loadMore();
    await notifier.loadMore();
    gate.complete(fakePage(2, start: 30));
    await first;

    expect(repo.calls.where((c) => c.offset == 30), hasLength(1));
  });

  test('tải thêm lỗi: dừng tự tải tiếp, "Thử lại" tải tiếp được', () async {
    var fail = true;
    final repo = FakeTransactionRepository((_, offset) async {
      if (offset == 0) return fakePage(30, hasMore: true);
      if (fail) throw const WalletException('Mất kết nối');
      return fakePage(2, start: 30);
    });
    final container = makeContainer(repo);
    final sub = container.listen(
      transactionHistoryControllerProvider,
      (_, _) {},
    );
    addTearDown(sub.close);
    await settle();
    await settle();
    final notifier = container.read(
      transactionHistoryControllerProvider.notifier,
    );

    await notifier.loadMore();
    expect(sub.read().error, 'Mất kết nối');
    expect(sub.read().rows, hasLength(30));

    // Cuộn tiếp không gọi lại khi đang lỗi.
    await notifier.loadMore();
    await notifier.loadMore();
    expect(repo.calls.where((c) => c.offset == 30), hasLength(1));

    fail = false;
    await notifier.retry();
    expect(sub.read().error, isNull);
    expect(sub.read().rows, hasLength(32));
  });

  test('tải lần đầu lỗi: báo lỗi, retry tải lại từ đầu', () async {
    var fail = true;
    final repo = FakeTransactionRepository((_, _) async {
      if (fail) throw const WalletException('Không thể kết nối máy chủ.');
      return fakePage(1);
    });
    final container = makeContainer(repo);
    final sub = container.listen(
      transactionHistoryControllerProvider,
      (_, _) {},
    );
    addTearDown(sub.close);
    await settle();
    await settle();

    expect(sub.read().error, 'Không thể kết nối máy chủ.');
    expect(sub.read().isLoading, isFalse);

    fail = false;
    await container.read(transactionHistoryControllerProvider.notifier).retry();
    expect(sub.read().error, isNull);
    expect(sub.read().rows, hasLength(1));
    expect(repo.calls.every((c) => c.offset == 0), isTrue);
  });

  test('refreshIfStale: còn mới (<30s) thì không gọi lại', () async {
    final repo = FakeTransactionRepository((_, _) async => fakePage(1));
    final container = makeContainer(repo);
    final sub = container.listen(
      transactionHistoryControllerProvider,
      (_, _) {},
    );
    addTearDown(sub.close);
    await settle();
    await settle();

    await container
        .read(transactionHistoryControllerProvider.notifier)
        .refreshIfStale();

    expect(repo.calls, hasLength(1));
  });

  test('chưa đăng nhập: không gọi máy chủ', () async {
    final repo = FakeTransactionRepository((_, _) async => fakePage(1));
    final container = makeContainer(repo, user: null);
    final sub = container.listen(
      transactionHistoryControllerProvider,
      (_, _) {},
    );
    addTearDown(sub.close);
    await settle();
    await settle();

    expect(repo.calls, isEmpty);
    expect(sub.read().rows, isEmpty);
    expect(sub.read().isLoading, isFalse);
  });
}
