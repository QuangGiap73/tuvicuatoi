import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/palm/data/palm_repository.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_billing.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_error.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_result_provider.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_unlock_provider.dart';
import 'package:tuvicuatoi/features/palm/state/palm_unlock_state.dart';

import 'palm_fakes.dart';

const _id = 'scan-1';

void main() {
  group('mô hình billing', () {
    test('PalmProduct đọc đúng mẫu máy chủ', () {
      final p = PalmProduct.fromJson({
        'sku_code': 'UNLOCK_SCAN',
        'name_vi': 'Gói',
        'unit_price_vnd': 39000,
        'coin_cost': 1950,
        'includes_royal_pdf': false,
        'includes_avatar_frames': true,
        'is_already_unlocked': false,
      });
      expect(p.skuCode, 'UNLOCK_SCAN');
      expect(p.coinCost, 1950);
      expect(p.priceVnd, 39000);
      expect(p.includesRoyalPdf, isFalse);
    });

    test('PalmCoinQuote: đủ/thiếu Xu', () {
      final enough = PalmCoinQuote.fromJson({
        'sku_code': 'X',
        'total_coins': 1950,
        'balance': 2000,
      });
      expect(enough.canAfford, isTrue);
      expect(enough.balanceAfter, 50);
      final short = PalmCoinQuote.fromJson({
        'total_coins': 1950,
        'balance': 100,
      });
      expect(short.canAfford, isFalse);
      expect(short.balanceAfter, -1850);
    });

    test('PalmCheckout đọc luận giải trả kèm, thiếu thì reading null', () {
      final bare = PalmCheckout.fromJson({'success': true, 'balance': 5});
      expect(bare.reading, isNull);
      final full = PalmCheckout.fromJson({
        'success': true,
        'balance': 5,
        'is_unlocked_full': true,
        'interpret_data': palmFixture('interpret_locked_sample'),
      });
      expect(full.reading, isNotNull);
      expect(full.balance, 5);
    });

    test('gói Ngự Thư chưa bán khi app chưa có PDF', () {
      final royal = PalmProduct.fromJson({
        'sku_code': 'ROYAL_BUNDLE',
        'includes_royal_pdf': true,
      });
      final plain = PalmProduct.fromJson({'sku_code': 'UNLOCK_SCAN'});
      expect(palmProductIsSellable(royal), palmPdfAvailable);
      expect(palmProductIsSellable(plain), isTrue);
    });
  });

  group('PalmUnlockController', () {
    late FakePalmRepository repo;
    late ProviderContainer container;

    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    }

    Future<void> start({int balance = 5000}) async {
      repo = FakePalmRepository()..coinBalance = balance;
      container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
          palmRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authControllerProvider.future);
      // Giữ sống màn kết quả (đã có dữ liệu) và bảng mở khóa như khi mở thật.
      container.listen(palmResultProvider(_id), (_, _) {});
      await container.read(palmResultProvider(_id).future);
      container.listen(palmUnlockProvider(_id), (_, _) {});
      await settle();
    }

    PalmUnlockState state() => container.read(palmUnlockProvider(_id));
    PalmUnlockController ctl() =>
        container.read(palmUnlockProvider(_id).notifier);

    test(
      'mở bảng: chỉ bán gói không kèm PDF, có báo giá, chưa trừ Xu',
      () async {
        await start();
        expect(state().phase, PalmUnlockPhase.ready);
        expect(state().products.map((p) => p.skuCode), ['UNLOCK_SCAN']);
        expect(state().selectedSku, 'UNLOCK_SCAN');
        expect(state().quote?.totalCoins, 1950);
        expect(state().canPay, isTrue);
        expect(repo.checkouts, isEmpty);
      },
    );

    test('lấy gói lỗi: báo lỗi, thử lại được', () async {
      repo = FakePalmRepository()
        ..failures['products'] = [PalmException.of(PalmErrorKind.offline)];
      container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
          palmRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authControllerProvider.future);
      container.listen(palmUnlockProvider(_id), (_, _) {});
      await settle();
      expect(state().phase, PalmUnlockPhase.failed);
      await ctl().load();
      await settle();
      expect(state().phase, PalmUnlockPhase.ready);
    });

    test('thiếu Xu: không cho trả, không gọi checkout', () async {
      await start(balance: 100);
      expect(state().quote?.canAfford, isFalse);
      expect(state().canPay, isFalse);
      await ctl().pay();
      expect(repo.checkouts, isEmpty);
    });

    test(
      'trả thành công: đúng giá đã báo, mở khóa, cập nhật số dư và lịch sử',
      () async {
        await start();
        final historyBefore = repo.historyCalls;
        await ctl().pay();
        await settle();

        expect(repo.checkouts, [('UNLOCK_SCAN', 1950)]);
        expect(state().phase, PalmUnlockPhase.done);
        expect(state().message, isNull);
        final data = container.read(palmResultProvider(_id)).requireValue;
        expect(data.reading.isUnlockedFull, isTrue);
        expect(data.reading.themes.every((t) => !t.hasLocked), isTrue);
        final user = container.read(authControllerProvider).requireValue!.user;
        expect(user.coinBalance, 3050);
        expect(repo.historyCalls, greaterThan(historyBefore));
      },
    );

    test('bấm trả hai lần liên tiếp: chỉ một lệnh trừ Xu', () async {
      await start();
      final hold = repo.holds['checkout'] = Completer<void>();
      final first = ctl().pay();
      await settle();
      expect(state().phase, PalmUnlockPhase.paying);
      await ctl().pay();
      hold.complete();
      await first;
      await settle();
      expect(repo.checkouts.length, 1);
    });

    test(
      'không đủ Xu ở máy chủ: báo lỗi, quay về chọn, không mở khóa',
      () async {
        await start();
        repo.failures['checkout'] = [
          PalmException.of(PalmErrorKind.insufficientCoins),
        ];
        await ctl().pay();
        await settle();
        expect(state().phase, PalmUnlockPhase.ready);
        expect(
          state().message,
          PalmException.of(PalmErrorKind.insufficientCoins).message,
        );
        expect(repo.unlockedScans, isEmpty);
      },
    );

    test('đã mở khóa từ trước (lỗi ERR đã mở): đồng bộ và xong', () async {
      await start();
      repo.unlockedScans.add(_id);
      repo.failures['checkout'] = [
        PalmException.of(PalmErrorKind.alreadyUnlocked),
      ];
      await ctl().pay();
      await settle();
      expect(state().phase, PalmUnlockPhase.done);
      expect(
        container
            .read(palmResultProvider(_id))
            .requireValue
            .reading
            .isUnlockedFull,
        isTrue,
      );
    });

    test('mất mạng nhưng máy chủ đã mở khóa: coi là thành công', () async {
      await start();
      repo.failures['checkout'] = [PalmException.of(PalmErrorKind.timeout)];
      // Máy chủ thực ra đã xử lý xong trước khi mạng đứt.
      repo.unlockedScans.add(_id);
      await ctl().pay();
      await settle();
      expect(state().phase, PalmUnlockPhase.done);
    });

    test(
      'mất mạng và chưa mở khóa: dặn kiểm tra trước khi thử lại, thử lại chỉ trả một lần',
      () async {
        await start();
        repo.failures['checkout'] = [PalmException.of(PalmErrorKind.offline)];
        await ctl().pay();
        await settle();
        expect(state().phase, PalmUnlockPhase.ready);
        expect(state().message, contains('kiểm tra lại số dư'));
        expect(repo.unlockedScans, isEmpty);

        await ctl().pay();
        await settle();
        expect(state().phase, PalmUnlockPhase.done);
        expect(repo.checkouts.length, 2);
        expect(repo.coinBalance, 5000 - 1950);
      },
    );

    test('lần quét đã mở khóa sẵn: không bán nữa, đồng bộ rồi xong', () async {
      repo = FakePalmRepository()..unlockedScans.add(_id);
      container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
          palmRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authControllerProvider.future);
      container.listen(palmResultProvider(_id), (_, _) {});
      await container.read(palmResultProvider(_id).future);
      container.listen(palmUnlockProvider(_id), (_, _) {});
      await settle();
      expect(state().phase, PalmUnlockPhase.done);
      expect(repo.checkouts, isEmpty);
    });
  });
}
