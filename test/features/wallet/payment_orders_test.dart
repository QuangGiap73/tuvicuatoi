import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/wallet/data/wallet_repository.dart';
import 'package:tuvicuatoi/features/wallet/domain/payment_order_view.dart';
import 'package:tuvicuatoi/features/wallet/domain/wallet_models.dart';
import 'package:tuvicuatoi/features/wallet/presentation/orders/payment_order_detail_page.dart';
import 'package:tuvicuatoi/features/wallet/presentation/orders/payment_orders_page.dart';

PaymentOrder _order(
  String id,
  String status, {
  String name = 'Gói Rương Tài Lộc',
  double amount = 99000,
  int coins = 500,
  int? balance,
  String type = 'COIN',
}) => PaymentOrder(
  id: id,
  orderCode: 'DH$id',
  productType: type,
  productName: name,
  amount: amount,
  status: status,
  coinsGranted: coins,
  coinBalance: balance,
  method: 'PAYOS',
  createdAt: DateTime(2026, 12, 15, 18, 43),
  paidAt: status == 'SUCCESS' ? DateTime(2026, 12, 15, 18, 45) : null,
  expiresAt: DateTime(2026, 12, 15, 19, 43),
);

class _Repo extends WalletRepository {
  _Repo(this.orders) : super(Dio());

  List<PaymentOrder> orders;
  Object? listError;
  int listCalls = 0;
  int detailCalls = 0;

  @override
  Future<List<PaymentOrder>> getMyOrders({CancelToken? cancelToken}) async {
    listCalls++;
    final error = listError;
    if (error != null) throw error;
    return orders;
  }

  @override
  Future<PaymentOrder> getOrder({
    required String orderId,
    CancelToken? cancelToken,
  }) async {
    detailCalls++;
    return orders.firstWhere((o) => o.id == orderId);
  }
}

late _Repo _repo;

Future<void> _pump(
  WidgetTester tester,
  List<PaymentOrder> orders, {
  String initial = '/',
  Object? listError,
  double width = 390,
}) async {
  tester.view.physicalSize = Size(width * 2, 800 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _repo = _Repo(orders)..listError = listError;
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const PaymentOrdersPage()),
      GoRoute(
        path: '${AppRoute.paymentOrders}/:id',
        builder: (_, state) =>
            PaymentOrderDetailPage(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoute.customerSupport,
        builder: (_, _) => const Scaffold(body: Text('trang CSKH')),
      ),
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
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

void main() {
  group('logic hiển thị', () {
    test('trạng thái đơn', () {
      expect(
        PaymentOrderStage.of(_order('1', 'PAID')),
        PaymentOrderStage.success,
      );
      expect(
        PaymentOrderStage.of(_order('1', 'processing')),
        PaymentOrderStage.pending,
      );
      expect(
        PaymentOrderStage.of(_order('1', 'EXPIRED')),
        PaymentOrderStage.expired,
      );
      expect(
        PaymentOrderStage.of(_order('1', 'CANCELED')),
        PaymentOrderStage.cancelled,
      );
      expect(PaymentOrderStage.of(_order('1', 'LẠ')), PaymentOrderStage.failed);
    });

    test('số tiền, giờ, loại sản phẩm, phương thức', () {
      expect(formatMoney(1250000), '1.250.000đ');
      expect(
        formatOrderTime(DateTime(2026, 12, 5, 9, 7)),
        '05/12/2026 · 09:07',
      );
      expect(formatOrderTime(null), '');
      expect(productTypeLabel('membership'), 'Gói hội viên');
      expect(productTypeLabel(''), '—');
      expect(paymentMethodLabel('payos'), 'Chuyển khoản VietQR');
      expect(paymentMethodLabel('GOOGLE_PLAY'), 'Google Play');
    });

    test('chỉ đơn thành công mới ghi "+Xu" trên dòng danh sách', () {
      expect(
        PaymentOrderRow.of(_order('1', 'SUCCESS')).subtitle,
        startsWith('+500 Xu'),
      );
      expect(
        PaymentOrderRow.of(_order('2', 'FAILED')).subtitle,
        isNot(contains('Xu')),
      );
    });
  });

  group('danh sách đơn', () {
    testWidgets('hiện từng đơn với số tiền và trạng thái', (tester) async {
      await _pump(tester, [
        _order('1', 'SUCCESS'),
        _order('2', 'PENDING', name: 'Gói VIP', amount: 199000, coins: 0),
        _order('3', 'FAILED'),
      ]);

      expect(find.text('99.000đ'), findsNWidgets(2));
      expect(find.text('199.000đ'), findsOneWidget);
      expect(find.text('Thành công'), findsOneWidget);
      expect(find.text('Đang chờ'), findsOneWidget);
      expect(find.text('Thất bại'), findsOneWidget);
      expect(_repo.listCalls, 1);
    });

    testWidgets('rỗng: có lối vào nạp Xu', (tester) async {
      await _pump(tester, const []);
      expect(find.text('Bạn chưa có đơn thanh toán nào.'), findsOneWidget);

      await tester.tap(find.text('Nạp Xu / VIP'));
      await tester.pumpAndSettle();
      expect(find.text('trang nạp Xu'), findsOneWidget);
    });

    testWidgets('lỗi: "Thử lại" tải lại được', (tester) async {
      await _pump(tester, [
        _order('1', 'SUCCESS'),
      ], listError: const WalletException('Không thể kết nối máy chủ.'));
      expect(find.text('Không thể kết nối máy chủ.'), findsOneWidget);

      _repo.listError = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Gói Rương Tài Lộc'), findsOneWidget);
    });

    testWidgets('chạm một đơn mở chi tiết của đơn đó', (tester) async {
      await _pump(tester, [_order('1', 'SUCCESS', balance: 750)]);

      await tester.tap(find.text('Gói Rương Tài Lộc'));
      await tester.pumpAndSettle();

      expect(find.text('Chi Tiết Đơn Thanh Toán'), findsOneWidget);
      expect(find.text('THANH TOÁN THÀNH CÔNG'), findsOneWidget);
      expect(_repo.detailCalls, 1);
    });
  });

  group('chi tiết đơn', () {
    testWidgets('thành công: đủ thông tin, Xu nhận được, không có nút phụ', (
      tester,
    ) async {
      await _pump(tester, [
        _order('1', 'SUCCESS', balance: 750),
      ], initial: '${AppRoute.paymentOrders}/1');

      expect(find.text('THANH TOÁN THÀNH CÔNG'), findsOneWidget);
      expect(find.text('99.000đ'), findsOneWidget);
      expect(find.text('DH1'), findsOneWidget);
      expect(find.text('Xu nhận được'), findsOneWidget);
      expect(find.text('+500 Xu'), findsOneWidget);
      expect(find.text('750 Xu'), findsOneWidget);
      expect(find.text('Chuyển khoản VietQR'), findsOneWidget);
      expect(find.text('Thanh toán lúc'), findsOneWidget);
      expect(find.text('Liên hệ CSKH'), findsNothing);
      expect(find.text('Cập nhật trạng thái'), findsNothing);
    });

    testWidgets('đang chờ: có nút cập nhật gọi lại máy chủ', (tester) async {
      await _pump(tester, [
        _order('2', 'PENDING', coins: 0),
      ], initial: '${AppRoute.paymentOrders}/2');
      expect(find.text('ĐANG CHỜ THANH TOÁN'), findsOneWidget);
      expect(find.text('Hết hạn lúc'), findsOneWidget);
      expect(_repo.detailCalls, 1);

      await tester.tap(find.text('Cập nhật trạng thái'));
      await tester.pump();
      await tester.pump();

      expect(_repo.detailCalls, 2);
    });

    testWidgets(
      'thất bại: Xu của gói không ghi là "nhận được", có lối vào CSKH',
      (tester) async {
        await _pump(tester, [
          _order('3', 'FAILED'),
        ], initial: '${AppRoute.paymentOrders}/3');

        expect(find.text('THANH TOÁN KHÔNG THÀNH CÔNG'), findsOneWidget);
        expect(find.text('Xu nhận được'), findsNothing);
        expect(find.text('Xu của gói'), findsOneWidget);

        await tester.tap(find.text('Liên hệ CSKH'));
        await tester.pumpAndSettle();
        expect(find.text('trang CSKH'), findsOneWidget);
      },
    );
  });

  for (final width in [288.0, 360.0]) {
    testWidgets('danh sách không tràn ở ${width.toInt()}dp', (tester) async {
      await _pump(tester, [
        _order('1', 'SUCCESS', name: 'Gói Hội Viên VIP Trọn Đời Đặc Biệt'),
      ], width: width);
      expect(tester.takeException(), isNull);
    });

    testWidgets('chi tiết không tràn ở ${width.toInt()}dp', (tester) async {
      await _pump(
        tester,
        [
          _order(
            '1',
            'SUCCESS',
            balance: 100,
            name: 'Gói Hội Viên VIP Trọn Đời',
          ),
        ],
        initial: '${AppRoute.paymentOrders}/1',
        width: width,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
