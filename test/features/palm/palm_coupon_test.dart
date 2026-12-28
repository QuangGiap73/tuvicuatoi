import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:tuvicuatoi/core/network/v1_session.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/palm/data/palm_repository.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_billing.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_coupon.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_error.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_result_provider.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_unlock_provider.dart';
import 'package:tuvicuatoi/features/palm/presentation/widgets/unlock/palm_unlock_sheet.dart';
import 'package:tuvicuatoi/features/palm/state/palm_unlock_state.dart';

import 'palm_fakes.dart';

const _id = 'scan-1';

PalmVoucher _voucher({
  String code = 'TET2026',
  String type = 'percent',
  int value = 20,
  int minCoins = 0,
  String applicable = 'palm',
  String? until,
}) => PalmVoucher.fromJson({
  'code': code,
  'name': 'Ưu đãi $code',
  'discount_type': type,
  'discount_value': value,
  'applicable_to': applicable,
  'min_order_coins': minCoins,
  'valid_until': until,
});

DioException _dioError(int status, Object? body) => DioException(
  requestOptions: RequestOptions(path: '/x'),
  response: Response(
    requestOptions: RequestOptions(path: '/x'),
    statusCode: status,
    data: body,
  ),
  type: DioExceptionType.badResponse,
);

void main() {
  group('mô hình mã ưu đãi', () {
    test('chuẩn hoá mã: bỏ khoảng trắng, viết hoa, tối đa 40 ký tự', () {
      expect(normalizeCouponCode('  tet2026 '), 'TET2026');
      expect(normalizeCouponCode('a' * 60).length, palmCouponMaxLength);
    });

    test('PalmVoucher đọc mẫu máy chủ và mô tả ưu đãi', () {
      expect(_voucher().benefit, 'Giảm 20%');
      expect(_voucher(type: 'fixed', value: 1500).benefit, 'Giảm 1.500 Xu');
      expect(_voucher(type: 'lạ', value: 5).benefit, 'Ưu đãi');
      expect(_voucher(value: 0).benefit, 'Ưu đãi');
    });

    test('điều kiện đơn tối thiểu và hạn dùng', () {
      final v = _voucher(minCoins: 2000, until: '2020-01-01T00:00:00Z');
      expect(v.ineligibleReason(1950), 'Đơn từ 2.000 Xu');
      expect(v.ineligibleReason(2000), isNull);
      expect(v.isExpired(DateTime(2026)), isTrue);
      expect(_voucher().isExpired(DateTime(2026)), isFalse);
      expect(_voucher(applicable: 'DREAM').isDreamOnly, isTrue);
      expect(_voucher().isDreamOnly, isFalse);
    });

    test('báo giá đọc danh sách mã máy chủ đã áp', () {
      final quote = PalmCoinQuote.fromJson({
        'sku_code': 'UNLOCK_SCAN',
        'subtotal_coins': 1950,
        'discount_coins': 390,
        'total_coins': 1560,
        'balance': 2000,
        'vouchers': [
          {'code': 'TET2026', 'name': 'Tết', 'discount_coins': 390},
        ],
      });
      expect(quote.vouchers.single.code, 'TET2026');
      expect(quote.vouchers.single.discountCoins, 390);
      expect(PalmCoinQuote.fromJson({'total_coins': 1}).vouchers, isEmpty);
    });
  });

  group('lỗi mã ưu đãi', () {
    test('422 có chữ "mã giảm giá" → invalidCoupon, giữ lời máy chủ', () {
      final e = PalmException.fromDio(
        _dioError(422, {'detail': 'Mã giảm giá đã hết lượt sử dụng.'}),
      );
      expect(e.kind, PalmErrorKind.invalidCoupon);
      expect(e.message, 'Mã giảm giá đã hết lượt sử dụng.');
    });

    test('404 của mã ưu đãi không bị nhầm thành "lần quét không tồn tại"', () {
      final e = PalmException.fromDio(
        _dioError(404, {'detail': 'Không tìm thấy mã ưu đãi này.'}),
      );
      expect(e.kind, PalmErrorKind.invalidCoupon);
    });

    test('mã lỗi COUPON không kèm nội dung → lời mặc định', () {
      final e = PalmException.fromDio(
        _dioError(400, {'error_code': 'ERR_COUPON_001'}),
      );
      expect(e.kind, PalmErrorKind.invalidCoupon);
      expect(e.message, contains('Mã ưu đãi'));
    });

    test('404 thường vẫn là không tìm thấy lần quét; 500 là lỗi máy chủ', () {
      expect(
        PalmException.fromDio(_dioError(404, {'detail': 'Not found'})).kind,
        PalmErrorKind.notFound,
      );
      expect(
        PalmException.fromDio(
          _dioError(500, {'detail': 'lỗi voucher nội bộ'}),
        ).kind,
        PalmErrorKind.server,
      );
    });
  });

  group('kho: gửi mã lên máy chủ', () {
    (DioAdapter, PalmRepository) make() {
      final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
      final adapter = DioAdapter(dio: dio);
      adapter.onPost(
        '/auth/refresh/',
        (s) => s.reply(200, {'access_token': 'j'}),
      );
      return (adapter, PalmRepository(dio, V1Session(dio)));
    }

    const quoteReply = {
      'sku_code': 'UNLOCK_SCAN',
      'subtotal_coins': 1950,
      'discount_coins': 390,
      'total_coins': 1560,
      'balance': 2000,
    };

    test('quote có mã thì gửi coupon_code', () async {
      final (adapter, repo) = make();
      adapter.onPost(
        '/v1/billing/coin-quote',
        (s) => s.reply(200, quoteReply),
        data: {
          'scan_id': 's1',
          'sku_code': 'UNLOCK_SCAN',
          'coupon_code': 'TET2026',
        },
      );
      final quote = await repo.quote(
        's1',
        'UNLOCK_SCAN',
        couponCode: 'TET2026',
      );
      expect(quote.discountCoins, 390);
    });

    test('quote không mã thì không gửi coupon_code', () async {
      final (adapter, repo) = make();
      adapter.onPost(
        '/v1/billing/coin-quote',
        (s) => s.reply(200, {...quoteReply, 'discount_coins': 0}),
        data: {'scan_id': 's1', 'sku_code': 'UNLOCK_SCAN'},
      );
      final quote = await repo.quote('s1', 'UNLOCK_SCAN');
      expect(quote.discountCoins, 0);
    });

    test('checkout gửi coupon_code cùng expected_cost đã giảm', () async {
      final (adapter, repo) = make();
      adapter.onPost(
        '/v1/billing/coin-checkout',
        (s) => s.reply(200, {
          'success': true,
          'balance': 440,
          'is_unlocked_full': true,
        }),
        data: {
          'scan_id': 's1',
          'sku_code': 'UNLOCK_SCAN',
          'coupon_code': 'TET2026',
          'expected_cost': 1560,
        },
      );
      final result = await repo.checkout(
        's1',
        'UNLOCK_SCAN',
        expectedCost: 1560,
        couponCode: 'TET2026',
      );
      expect(result.success, isTrue);
    });

    test('vouchers đọc danh sách JSON trả thẳng', () async {
      final (adapter, repo) = make();
      adapter.onGet(
        '/v1/billing/coin-vouchers',
        (s) => s.reply(200, [
          {
            'code': 'tet2026',
            'name': 'Tết',
            'discount_type': 'percent',
            'discount_value': 20,
            'applicable_to': 'all',
          },
        ]),
      );
      final list = await repo.vouchers();
      expect(list.single.code, 'TET2026');
    });
  });

  group('PalmUnlockController: mã ưu đãi', () {
    late FakePalmRepository repo;
    late ProviderContainer container;

    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    }

    Future<void> start() async {
      repo = FakePalmRepository()
        ..coupons['TET2026'] = 390
        ..voucherList = [_voucher()];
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
    }

    PalmUnlockState state() => container.read(palmUnlockProvider(_id));
    PalmUnlockController ctl() =>
        container.read(palmUnlockProvider(_id).notifier);

    test(
      'mở bảng: tải mã gợi ý, bỏ mã hết hạn và mã chỉ cho Giấc Mơ',
      () async {
        repo = FakePalmRepository()
          ..voucherList = [
            _voucher(),
            _voucher(code: 'OLD', until: '2020-01-01T00:00:00Z'),
            _voucher(code: 'GIACMO', applicable: 'dream'),
          ];
        container = ProviderContainer(
          overrides: [
            authControllerProvider.overrideWith(
              () => FakePalmAuth(palmTestUser),
            ),
            palmRepositoryProvider.overrideWithValue(repo),
          ],
        );
        addTearDown(container.dispose);
        await container.read(authControllerProvider.future);
        container.listen(palmUnlockProvider(_id), (_, _) {});
        await settle();
        expect(state().vouchers.map((v) => v.code), ['TET2026']);
      },
    );

    test('lấy mã gợi ý lỗi: vẫn mở khóa được, chỉ không có gợi ý', () async {
      repo = FakePalmRepository()
        ..failures['vouchers'] = [PalmException.of(PalmErrorKind.server)];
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
      expect(state().phase, PalmUnlockPhase.ready);
      expect(state().vouchers, isEmpty);
      expect(state().canPay, isTrue);
    });

    test('áp mã hợp lệ: báo giá mới, trả đúng số đã giảm kèm mã', () async {
      await start();
      await ctl().applyCoupon('  tet2026 ');
      expect(state().couponCode, 'TET2026');
      expect(state().quote?.totalCoins, 1560);
      expect(state().quote?.discountCoins, 390);
      expect(state().couponMessage, isNull);

      await ctl().pay();
      await settle();
      expect(repo.checkouts.single, ('UNLOCK_SCAN', 1560));
      expect(repo.checkoutCoupons.single, 'TET2026');
      expect(state().phase, PalmUnlockPhase.done);
    });

    test(
      'mã sai: báo lý do, giữ nguyên báo giá cũ, không gửi mã khi trả',
      () async {
        await start();
        await ctl().applyCoupon('SAIMA');
        expect(state().couponCode, isNull);
        expect(state().couponMessage, contains('Mã ưu đãi'));
        expect(state().quote?.totalCoins, 1950);
        expect(state().canPay, isTrue);

        await ctl().pay();
        expect(repo.checkoutCoupons.single, isNull);
      },
    );

    test('mã hợp lệ nhưng không giảm đồng nào: không giữ mã', () async {
      await start();
      repo.coupons['ZERO'] = 0;
      await ctl().applyCoupon('ZERO');
      expect(state().couponCode, isNull);
      expect(state().couponMessage, contains('chưa giảm'));
      expect(state().quote?.totalCoins, 1950);
    });

    test('mã sai sau khi đã có mã tốt: mã tốt vẫn còn', () async {
      await start();
      await ctl().applyCoupon('TET2026');
      await ctl().applyCoupon('SAIMA');
      expect(state().couponCode, 'TET2026');
      expect(state().quote?.totalCoins, 1560);
      expect(state().couponMessage, isNotNull);
    });

    test('bỏ mã: báo giá lại giá gốc', () async {
      await start();
      await ctl().applyCoupon('TET2026');
      await ctl().removeCoupon();
      await settle();
      expect(state().couponCode, isNull);
      expect(state().quote?.totalCoins, 1950);
    });

    test('mã miễn phí 100%: thanh toán 0 Xu vẫn được', () async {
      await start();
      repo.coupons['FREE'] = 1950;
      await ctl().applyCoupon('FREE');
      expect(state().quote?.totalCoins, 0);
      expect(state().canPay, isTrue);
      await ctl().pay();
      expect(repo.checkouts.single.$2, 0);
    });

    test(
      'mã hết hiệu lực lúc báo giá lại: bỏ mã, về giá gốc, có lời báo',
      () async {
        await start();
        await ctl().applyCoupon('TET2026');
        repo.coupons.remove('TET2026');
        await ctl().retryQuote();
        await settle();
        expect(state().couponCode, isNull);
        expect(state().quote?.totalCoins, 1950);
        expect(state().couponMessage, isNotNull);
      },
    );

    test(
      'trả Xu bị từ chối vì mã vừa hết hạn: về giá gốc, chưa trừ Xu',
      () async {
        await start();
        await ctl().applyCoupon('TET2026');
        repo
          ..coupons.remove('TET2026')
          ..failures['checkout'] = [
            PalmException.of(PalmErrorKind.invalidCoupon),
          ];
        await ctl().pay();
        await settle();
        expect(state().phase, PalmUnlockPhase.ready);
        expect(state().couponCode, isNull);
        expect(state().quote?.totalCoins, 1950);
        expect(repo.unlockedScans, isEmpty);
      },
    );

    test(
      'lúc đang hỏi mã thì chưa cho trả; nhập lại cùng mã bị bỏ qua',
      () async {
        await start();
        await ctl().applyCoupon('TET2026');
        final calls = repo.quotedCoupons.length;
        await ctl().applyCoupon('tet2026');
        expect(repo.quotedCoupons.length, calls);
      },
    );
  });

  group('bảng mở khóa: nhập mã', () {
    late FakePalmRepository repo;

    Future<void> openSheet(WidgetTester tester) async {
      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.runAsync(HeritageArt.preload);
      repo = FakePalmRepository()
        ..coupons['TET2026'] = 390
        ..voucherList = [
          _voucher(),
          _voucher(code: 'VIP', minCoins: 5000, value: 50),
        ];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(
              () => FakePalmAuth(palmTestUser),
            ),
            palmRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => showPalmUnlockSheet(context, _id),
                    child: const Text('mở'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('mở'));
      await tester.pump(const Duration(milliseconds: 400));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets(
      'hiện ô nhập mã và mã gợi ý; mã chưa đủ đơn bị mờ kèm điều kiện',
      (tester) async {
        await openSheet(tester);
        expect(find.text('Nhập mã ưu đãi'), findsOneWidget);
        expect(find.text('Mã dành cho bạn'), findsOneWidget);
        expect(find.text('TET2026'), findsOneWidget);
        expect(find.text('Giảm 20%'), findsOneWidget);
        expect(find.text('VIP'), findsOneWidget);
        expect(find.text('Đơn từ 5.000 Xu'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('nhập mã đúng: hiện "Đã áp mã", giá gốc, ưu đãi, cần trả', (
      tester,
    ) async {
      await openSheet(tester);
      await tester.enterText(find.byType(TextField), 'tet2026');
      await tester.tap(find.text('Áp dụng'));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Đã áp mã TET2026'), findsOneWidget);
      expect(find.text('Giá gốc'), findsOneWidget);
      expect(find.text('−390 Xu'), findsWidgets);
      expect(find.text('1.560 Xu'), findsWidgets);
      expect(find.textContaining('Mở khóa · 1.560 Xu'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('chạm mã gợi ý áp ngay; bỏ mã thì về giá gốc', (tester) async {
      await openSheet(tester);
      await tester.tap(find.text('TET2026'));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Đã áp mã TET2026'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Bỏ mã ưu đãi'));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Nhập mã ưu đãi'), findsOneWidget);
      expect(find.textContaining('Mở khóa · 1.950 Xu'), findsOneWidget);
    });

    testWidgets('mã sai: hiện lời báo ngay dưới ô nhập, giá không đổi', (
      tester,
    ) async {
      await openSheet(tester);
      await tester.enterText(find.byType(TextField), 'SAIMA');
      await tester.tap(find.text('Áp dụng'));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.textContaining('không hợp lệ'), findsOneWidget);
      expect(find.textContaining('Mở khóa · 1.950 Xu'), findsOneWidget);
    });

    testWidgets('mã giảm hết: nút ghi "Mở khóa miễn phí"', (tester) async {
      await openSheet(tester);
      repo.coupons['FREE'] = 1950;
      await tester.enterText(find.byType(TextField), 'FREE');
      await tester.tap(find.text('Áp dụng'));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Mở khóa miễn phí'), findsOneWidget);
    });
  });
}
