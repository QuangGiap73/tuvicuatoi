import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/wallet/data/wallet_repository.dart';
import 'package:tuvicuatoi/features/wallet/domain/wallet_models.dart';
import 'package:tuvicuatoi/features/wallet/presentation/providers/top_up_providers.dart';

class _Repo extends WalletRepository {
  _Repo() : super(Dio());

  int loads = 0;
  bool fail = false;

  @override
  Future<CoinPackageCatalog> getPackageCatalog({
    CancelToken? cancelToken,
  }) async {
    loads++;
    if (fail) throw const WalletException('Mất mạng');
    return const CoinPackageCatalog(
      packages: [
        CoinPackage(
          id: 'a',
          name: 'A',
          totalCoins: 500,
          bonusCoins: 0,
          price: 29000,
          description: '',
          badgeLabel: '',
        ),
      ],
      paymentSetting: PaymentSetting(),
    );
  }

  @override
  Future<List<MembershipPackage>> getMembershipPackages({
    CancelToken? cancelToken,
  }) async => const [];
}

void main() {
  late _Repo repo;
  late ProviderContainer container;

  setUp(() {
    repo = _Repo();
    container = ProviderContainer(
      overrides: [walletRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('mở lại khi dữ liệu còn mới thì không gọi mạng', () async {
    final controller = container.read(topUpControllerProvider.notifier);
    await settle();
    expect(repo.loads, 1);
    await controller.refreshIfStale();
    await controller.refreshIfStale();
    expect(repo.loads, 1);
  });

  test('lần tải đầu đang chạy thì refreshIfStale bỏ qua', () async {
    final controller = container.read(topUpControllerProvider.notifier);
    await controller.refreshIfStale();
    await settle();
    expect(repo.loads, 1);
  });

  test('lần tải đầu lỗi: mở lại sẽ tự thử lại', () async {
    repo.fail = true;
    final controller = container.read(topUpControllerProvider.notifier);
    await settle();
    await settle();
    expect(container.read(topUpControllerProvider).error, 'Mất mạng');
    repo.fail = false;
    await controller.refreshIfStale();
    expect(repo.loads, 2);
    expect(container.read(topUpControllerProvider).coinPackages, hasLength(1));
    expect(container.read(topUpControllerProvider).error, isNull);
  });
}
