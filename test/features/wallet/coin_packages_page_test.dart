import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/wallet/data/google_play_billing_service.dart';
import 'package:tuvicuatoi/features/wallet/data/wallet_repository.dart';
import 'package:tuvicuatoi/features/wallet/domain/package_view.dart';
import 'package:tuvicuatoi/features/wallet/domain/wallet_models.dart';
import 'package:tuvicuatoi/features/wallet/presentation/controllers/google_play_billing_controller.dart';
import 'package:tuvicuatoi/features/wallet/presentation/packages/coin_packages_page.dart';
import 'package:tuvicuatoi/features/wallet/presentation/providers/package_providers.dart';
import 'package:tuvicuatoi/features/wallet/presentation/state/top_up_state.dart';

CoinPackage _coin(
  String id,
  int coins, {
  int bonus = 0,
  double price = 29000,
  String badge = '',
}) => CoinPackage(
  id: id,
  name: 'Gói $id',
  totalCoins: coins,
  bonusCoins: bonus,
  price: price,
  description: '',
  badgeLabel: badge,
);

MembershipPackage _member(
  String code, {
  double price = 99000,
  double original = 0,
  bool recommended = false,
  String badge = '',
  String period = 'tháng',
}) => MembershipPackage(
  id: code,
  code: code,
  name: 'VIP $code',
  tagline: 'Ghi chú $code',
  price: price,
  originalPrice: original,
  periodLabel: period,
  badgeLabel: badge,
  isRecommended: recommended,
  maxSavedCharts: 10,
  aiDailyLimit: 30,
  coinsGranted: 300,
  hasAiChatHistory: true,
  hasPriorityServer: false,
  hasPdfExport: true,
);

class _Repo extends WalletRepository {
  _Repo({this.coins = const [], this.members = const [], this.error})
    : super(Dio());

  List<CoinPackage> coins;
  List<MembershipPackage> members;
  Object? error;
  int loads = 0;

  @override
  Future<CoinPackageCatalog> getPackageCatalog({
    CancelToken? cancelToken,
  }) async {
    loads++;
    if (error != null) throw error!;
    return CoinPackageCatalog(
      packages: coins,
      paymentSetting: const PaymentSetting(),
    );
  }

  @override
  Future<List<MembershipPackage>> getMembershipPackages({
    CancelToken? cancelToken,
  }) async => members;

  @override
  Future<FeatureCosts> getFeatureCosts({CancelToken? cancelToken}) async =>
      const FeatureCosts({'ai_chat': 5});
}

class _Billing implements GooglePlayBillingService {
  _Billing(this.products);

  final Map<String, ProductDetails> products;
  final purchasesController = StreamController<List<PurchaseDetails>>();
  final bought = <String>[];

  @override
  Stream<List<PurchaseDetails>> get purchases => purchasesController.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<ProductDetailsResponse> loadProducts() async => ProductDetailsResponse(
    productDetails: products.values.toList(),
    notFoundIDs: const [],
  );

  @override
  Future<bool> buyCoinProduct(ProductDetails product) async {
    bought.add(product.id);
    return true;
  }

  @override
  Future<bool> buyMembership(ProductDetails product) async {
    bought.add(product.id);
    return true;
  }

  @override
  Future<void> complete(
    PurchaseDetails purchase, {
    required bool consumable,
  }) async {}
}

ProductDetails _product(String id, String price) => ProductDetails(
  id: id,
  title: id,
  description: '',
  price: price,
  rawPrice: 1,
  currencyCode: 'VND',
);

class _Auth extends AuthController {
  _Auth(this.session);
  final AuthSession? session;

  @override
  Future<AuthSession?> build() async => session;
}

AuthSession _session({String? packageCode, int balance = 250}) => AuthSession(
  token: 't',
  user: AuthUser(
    id: 'u1',
    email: 'a@example.com',
    fullName: 'Người Dùng',
    coinBalance: balance,
    isPremium: packageCode != null,
    role: 'member',
    authProvider: 'credentials',
    packageCode: packageCode,
  ),
);

late _Repo _repo;
late _Billing _billing;

Future<void> _pump(
  WidgetTester tester, {
  List<CoinPackage> coins = const [],
  List<MembershipPackage> members = const [],
  Object? error,
  TopUpTab tab = TopUpTab.coins,
  Map<String, ProductDetails> products = const {},
  bool storeEnabled = true,
  AuthSession? session,
  double width = 390,
}) async {
  tester.view.physicalSize = Size(width * 2, 1600);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _repo = _Repo(coins: coins, members: members, error: error);
  _billing = _Billing(products);
  addTearDown(_billing.purchasesController.close);
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => CoinPackagesPage(initialTab: tab),
      ),
      GoRoute(
        path: AppRoute.coinTransactions,
        builder: (_, _) => const Scaffold(body: Text('trang lịch sử')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        walletRepositoryProvider.overrideWithValue(_repo),
        googlePlayBillingServiceProvider.overrideWithValue(_billing),
        storeBillingEnabledProvider.overrideWithValue(storeEnabled),
        authControllerProvider.overrideWith(() => _Auth(session ?? _session())),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

final _fourCoins = [
  _coin('b', 350, bonus: 50, price: 79000, badge: 'Tiết kiệm 15%'),
  _coin('a', 100, badge: 'Trải nghiệm'),
  _coin('d', 2500, bonus: 500, price: 499000, badge: 'Ưu đãi nhất'),
  _coin('c', 900, bonus: 150, price: 199000, badge: 'Phổ biến'),
];

void main() {
  group('logic hiển thị gói', () {
    test('gói Xu xếp từ nhỏ đến lớn, gán tranh theo thứ hạng', () {
      final views = CoinPackageView.of(_fourCoins);
      expect(views.map((v) => v.coinsLabel), [
        '100 Xu',
        '350 Xu',
        '900 Xu',
        '2.500 Xu',
      ]);
      expect(views.map((v) => v.art).toSet().length, 4);
      expect(views[1].bonusLabel, '+50 Xu');
      expect(views[0].bonusLabel, isNull);
      expect(views[0].priceLabel, '29.000đ');
      expect(views[3].tag, 'Ưu đãi nhất');
    });

    test('gói thứ năm trở đi dùng tranh lớn nhất, không lỗi chỉ số', () {
      final views = CoinPackageView.of([
        for (var i = 1; i <= 6; i++) _coin('$i', i * 100),
      ]);
      expect(views, hasLength(6));
      expect(views[5].art, views[3].art);
    });

    test('mã sản phẩm cửa hàng khớp theo tổng số Xu', () {
      final views = CoinPackageView.of([_coin('a', 500), _coin('b', 777)]);
      expect(views[0].productId, 'coins_starter_500');
      expect(views[1].productId, isNull);
    });

    test('hội viên: ẩn gói miễn phí, gói nổi bật đứng đầu', () {
      final catalog = MembershipCatalog.of([
        _member('FREE', price: 0),
        _member('BASIC', price: 99000),
        _member(
          'PREMIUM_MONTHLY',
          price: 599000,
          original: 1198000,
          recommended: true,
          period: 'năm',
        ),
      ]);
      expect(catalog.featured?.code, 'PREMIUM_MONTHLY');
      expect(catalog.others.map((v) => v.code), ['BASIC']);
      expect(catalog.featured?.badge, 'PHỔ BIẾN NHẤT · TIẾT KIỆM 50%');
      expect(catalog.featured?.priceLabel, '599.000đ');
      expect(catalog.others.single.badge, '');
    });

    test(
      'không có gói nổi bật thì gói đắt nhất làm thẻ lớn; rỗng thì trống',
      () {
        final catalog = MembershipCatalog.of([
          _member('A', price: 50000),
          _member('B', price: 80000),
        ]);
        expect(catalog.featured?.code, 'B');
        expect(MembershipCatalog.of([_member('F', price: 0)]).isEmpty, isTrue);
        expect(MembershipCatalog.of(const []).isEmpty, isTrue);
      },
    );

    test('quyền lợi chỉ gồm điều máy chủ khai báo', () {
      final benefits = MembershipView.benefitsOf(_member('BASIC'));
      expect(benefits, [
        'Lưu tối đa 10 lá số',
        '30 câu hỏi AI mỗi ngày',
        'Tặng 300 Xu',
        'Lưu lịch sử AI Chat',
        'Xuất bản in và PDF tiêu chuẩn',
      ]);
    });

    test('nhãn "tiết kiệm" của máy chủ không bị lặp', () {
      final view = MembershipView.from(
        _member(
          'P',
          price: 50,
          original: 100,
          badge: 'Tiết kiệm nhất',
          recommended: true,
        ),
      );
      expect(view.badge, 'Tiết kiệm nhất');
    });

    test('PackagePurchase: nhãn chặn', () {
      expect(const PackagePurchase().blockedLabel, 'Chưa khả dụng');
      expect(
        const PackagePurchase(available: true, busy: true).blockedLabel,
        'Đang xử lý…',
      );
      expect(const PackagePurchase(available: true).blockedLabel, isNull);
    });
  });

  group('trang Nạp Xu', () {
    testWidgets('tab Nạp Xu Lẻ hiện kho báu, 4 gói, nhãn và số dư', (
      tester,
    ) async {
      await _pump(
        tester,
        coins: _fourCoins,
        products: {'coins_starter_500': _product('coins_starter_500', '₫1')},
      );
      expect(find.text('VIP & Nạp Xu'), findsOneWidget);
      expect(find.text('250 Xu'), findsOneWidget);
      expect(find.text('Kho Báu Xu Hoàng Gia'), findsOneWidget);
      for (final text in [
        '100 Xu',
        '350 Xu',
        '900 Xu',
        '2.500 Xu',
        '+50 Xu',
        '+500 Xu',
        'Trải nghiệm',
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }
      expect(find.text('Hỏi AI sau khi hết lượt miễn phí'), findsOneWidget);
    });

    testWidgets(
      'chưa có sản phẩm trên cửa hàng: bấm thẻ báo lý do, không mua',
      (tester) async {
        await _pump(tester, coins: _fourCoins);
        await tester.tap(find.text('100 Xu'));
        await tester.pump();
        expect(
          find.textContaining('chưa khả dụng trên cửa hàng'),
          findsOneWidget,
        );
        expect(_billing.bought, isEmpty);
      },
    );

    testWidgets('có sản phẩm: hiện giá cửa hàng và bấm thẻ là mua', (
      tester,
    ) async {
      await _pump(
        tester,
        coins: [_coin('a', 500, price: 29000, badge: 'Trải nghiệm')],
        products: {
          'coins_starter_500': _product('coins_starter_500', '₫30.000'),
        },
      );
      expect(find.text('₫30.000'), findsOneWidget);
      expect(find.text('29.000đ'), findsNothing);
      await tester.tap(find.text('500 Xu'));
      await tester.pump();
      expect(_billing.bought, ['coins_starter_500']);
    });

    testWidgets('nền tảng không có thanh toán cửa hàng: thẻ không bấm mua', (
      tester,
    ) async {
      await _pump(
        tester,
        coins: [_coin('a', 500)],
        products: {
          'coins_starter_500': _product('coins_starter_500', '₫30.000'),
        },
        storeEnabled: false,
      );
      await tester.tap(find.text('500 Xu'));
      await tester.pump();
      expect(
        find.textContaining('chưa khả dụng trên cửa hàng'),
        findsOneWidget,
      );
      expect(_billing.bought, isEmpty);
    });

    testWidgets('lỗi tải gói: báo lỗi và thử lại được', (tester) async {
      await _pump(tester, error: const WalletException('Mất mạng'));
      expect(find.text('Mất mạng'), findsOneWidget);
      _repo.error = null;
      _repo.coins = [_coin('a', 100)];
      await tester.tap(find.text('Thử lại'));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      expect(find.text('100 Xu'), findsWidgets);
    });

    testWidgets('không có gói Xu: báo trống', (tester) async {
      await _pump(tester, members: [_member('BASIC')], tab: TopUpTab.coins);
      expect(find.text('Hiện chưa có gói Xu nào.'), findsOneWidget);
    });

    testWidgets('liên kết cuối trang mở lịch sử giao dịch', (tester) async {
      await _pump(tester, coins: _fourCoins);
      final link = find.text('Xem lịch sử giao dịch', findRichText: true);
      await tester.ensureVisible(link);
      await tester.pump();
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(find.text('trang lịch sử'), findsOneWidget);
    });

    testWidgets('hàng mã ưu đãi báo "sắp ra mắt"', (tester) async {
      await _pump(tester, coins: _fourCoins);
      await tester.ensureVisible(find.text('Áp dụng mã ưu đãi từ Túi Gấm'));
      await tester.pump();
      await tester.tap(find.text('Áp dụng mã ưu đãi từ Túi Gấm'));
      await tester.pump();
      expect(find.textContaining('Túi Gấm sẽ ra mắt'), findsOneWidget);
    });
  });

  group('tab Hội Viên', () {
    final members = [
      _member('FREE', price: 0),
      _member('BASIC', price: 99000),
      _member(
        'PREMIUM_MONTHLY',
        price: 599000,
        original: 1198000,
        recommended: true,
        period: 'năm',
      ),
    ];

    testWidgets('thẻ gỗ gụ + thẻ cơ bản, ẩn gói miễn phí', (tester) async {
      await _pump(tester, members: members, tab: TopUpTab.membership);
      expect(find.text('VIP PREMIUM_MONTHLY'), findsOneWidget);
      expect(find.text('599.000đ'), findsOneWidget);
      expect(find.text('/ năm'), findsOneWidget);
      expect(find.text('PHỔ BIẾN NHẤT · TIẾT KIỆM 50%'), findsOneWidget);
      expect(find.text('Lưu tối đa 10 lá số'), findsWidgets);
      expect(find.text('VIP BASIC'), findsOneWidget);
      expect(find.text('VIP FREE'), findsNothing);
      expect(find.text('Chưa khả dụng'), findsNWidgets(2));
    });

    testWidgets('có sản phẩm: "Đăng ký VIP" và "Chọn" mua đúng gói', (
      tester,
    ) async {
      await _pump(
        tester,
        members: members,
        tab: TopUpTab.membership,
        products: {
          'membership_premium': _product('membership_premium', '₫600.000'),
          'membership_basic': _product('membership_basic', '₫100.000'),
        },
      );
      expect(find.text('₫600.000'), findsOneWidget);
      await tester.tap(find.text('Đăng ký VIP'));
      await tester.pump();
      expect(_billing.bought, ['membership_premium']);
    });

    testWidgets('nút "Chọn" của thẻ cơ bản mua đúng gói cơ bản', (
      tester,
    ) async {
      await _pump(
        tester,
        members: [
          _member('PREMIUM_MONTHLY', price: 599000, recommended: true),
          _member('BASIC'),
        ],
        tab: TopUpTab.membership,
        products: {
          'membership_basic': _product('membership_basic', '₫100.000'),
        },
      );
      await tester.ensureVisible(find.text('Chọn'));
      await tester.pump();
      await tester.tap(find.text('Chọn'));
      await tester.pump();
      expect(_billing.bought, ['membership_basic']);
    });

    testWidgets('gói đang dùng hiện "Gói hiện tại" và không mua lại được', (
      tester,
    ) async {
      await _pump(
        tester,
        members: members,
        tab: TopUpTab.membership,
        session: _session(packageCode: 'PREMIUM_MONTHLY'),
        products: {
          'membership_premium': _product('membership_premium', '₫600.000'),
          'membership_basic': _product('membership_basic', '₫100.000'),
        },
      );
      expect(find.text('Gói hiện tại'), findsOneWidget);
      expect(find.text('Đăng ký VIP'), findsNothing);
      await tester.tap(find.text('Gói hiện tại'));
      await tester.pump();
      expect(_billing.bought, isEmpty);
    });

    testWidgets('chuyển tab bằng nút trên đầu trang', (tester) async {
      await _pump(
        tester,
        coins: _fourCoins,
        members: members,
        tab: TopUpTab.membership,
      );
      expect(find.text('Kho Báu Xu Hoàng Gia'), findsNothing);
      await tester.tap(find.text('Nạp Xu Lẻ'));
      await tester.pump();
      expect(find.text('Kho Báu Xu Hoàng Gia'), findsOneWidget);
      await tester.tap(find.text('Gói Hội Viên VIP'));
      await tester.pump();
      expect(find.text('VIP PREMIUM_MONTHLY'), findsOneWidget);
    });

    testWidgets('không có gói hội viên có phí: báo trống', (tester) async {
      await _pump(
        tester,
        coins: _fourCoins,
        members: [_member('FREE', price: 0)],
        tab: TopUpTab.membership,
      );
      expect(find.text('Hiện chưa có gói hội viên nào.'), findsOneWidget);
    });
  });

  group('hiệu năng', () {
    testWidgets('bấm mua một gói chỉ dựng lại đúng thẻ đó', (tester) async {
      await _pump(
        tester,
        coins: [_coin('a', 500), _coin('b', 1100), _coin('c', 2900)],
        products: {
          'coins_starter_500': _product('coins_starter_500', '₫1'),
          'coins_fortune_1100': _product('coins_fortune_1100', '₫2'),
          'coins_wealth_2900': _product('coins_wealth_2900', '₫3'),
        },
      );
      final counts = <String, int>{};
      final original = debugPrint;
      debugPrint = (message, {wrapWidth}) {
        final match = RegExp(r'Building (\w+)').firstMatch(message ?? '');
        if (match != null) {
          counts.update(match.group(1)!, (c) => c + 1, ifAbsent: () => 1);
        }
      };
      debugPrintRebuildDirtyWidgets = true;
      try {
        await tester.tap(find.text('500 Xu'));
        await tester.pump();
      } finally {
        debugPrintRebuildDirtyWidgets = false;
        debugPrint = original;
      }
      expect(_billing.bought, ['coins_starter_500']);
      expect(counts['CoinPackageCard'], 1);
      expect(counts['PackageTabs'], isNull);
      expect(counts['CoinTreasuryCard'], isNull);
    });
  });

  group('màn hình hẹp', () {
    for (final width in [288.0, 360.0]) {
      testWidgets('không tràn ở ${width.toInt()}dp (cả hai tab)', (
        tester,
      ) async {
        await _pump(
          tester,
          coins: _fourCoins,
          members: [
            _member(
              'PREMIUM_MONTHLY',
              price: 599000,
              original: 1198000,
              recommended: true,
              period: 'năm',
            ),
            _member('BASIC', price: 99000),
          ],
          tab: TopUpTab.membership,
          width: width,
        );
        final ex = tester.takeException();
        if (ex != null) debugPrint((ex as FlutterError).toStringDeep());
        expect(ex, isNull);
        await tester.tap(find.text('Nạp Xu Lẻ'));
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
