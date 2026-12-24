import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/features/ai_chat/presentation/state/ai_chat_launcher_suppression.dart';
import 'package:tuvicuatoi/features/unlock/data/voucher_repository.dart';
import 'package:tuvicuatoi/features/unlock/domain/unlock_request.dart';
import 'package:tuvicuatoi/features/unlock/domain/voucher_quote.dart';
import 'package:tuvicuatoi/features/unlock/presentation/unlock_confirm_sheet.dart';

class _FakeVouchers extends VoucherRepository {
  _FakeVouchers() : super(Dio());

  final calls = <String>[];

  @override
  Future<VoucherQuote> validate({
    required String code,
    required String featureKey,
    required int originalCost,
    CancelToken? cancelToken,
  }) async {
    calls.add('$code|$featureKey|$originalCost');
    if (code.trim().toUpperCase() == 'GIAM50XU') {
      return const VoucherQuote(
        code: 'GIAM50XU',
        discountCoins: 50,
        finalCost: 50,
      );
    }
    throw const VoucherException('Mã không tồn tại.');
  }
}

Future<
  ({
    ProviderContainer container,
    _FakeVouchers vouchers,
    List<UnlockConfirmation?> results,
  })
>
_pump(WidgetTester tester, {int balance = 250, double height = 800}) async {
  tester.view.physicalSize = Size(362 * 2, height * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final vouchers = _FakeVouchers();
  final results = <UnlockConfirmation?>[];
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async => results.add(
                  await showUnlockConfirmSheet(
                    context,
                    request: UnlockRequest(
                      title: 'Bản mệnh và thân',
                      note: 'Bản Chuyên Sâu',
                      originalCost: 100,
                      balance: balance,
                    ),
                  ),
                ),
                child: const Text('mở'),
              ),
            ),
          ),
        ),
      ),
      GoRoute(
        path: AppRoute.coinPackages,
        builder: (_, _) => const Scaffold(body: Text('TRANG NẠP XU')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [voucherRepositoryProvider.overrideWithValue(vouchers)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.tap(find.text('mở'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  return (
    container: ProviderScope.containerOf(tester.element(find.byType(Scaffold))),
    vouchers: vouchers,
    results: results,
  );
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('hiện giá gốc, số dư trước/sau và nút xác nhận', (tester) async {
    await _pump(tester);

    expect(find.text('Xác Nhận Mở Khóa Bằng Xu'), findsOneWidget);
    expect(
      find.textContaining('Bản mệnh và thân · Bản Chuyên Sâu'),
      findsOneWidget,
    );
    // Chi phí gốc và thanh toán thực tế (chưa có ưu đãi) cùng là 100 Xu.
    expect(find.text('100 Xu'), findsNWidgets(2));
    expect(find.text('Thanh toán thực tế:'), findsOneWidget);
    expect(find.text('250 Xu → còn 150 Xu'), findsOneWidget);
    expect(find.text('Xác nhận mở (100 Xu)'), findsOneWidget);
    expect(find.text('Hoặc Nâng VIP Mở Không Giới Hạn'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('áp mã hợp lệ: giảm giá, đổi số dư, trả mã khi xác nhận', (
    tester,
  ) async {
    final h = await _pump(tester);

    await tester.enterText(find.byType(TextField), 'giam50xu');
    await tester.tap(find.text('Áp dụng'));
    await _settle(tester);

    expect(h.vouchers.calls, ['giam50xu|READING_SECTION|100']);
    expect(find.text('Mã GIAM50XU:'), findsOneWidget);
    expect(find.text('-50 Xu'), findsOneWidget);
    expect(find.text('50 Xu'), findsOneWidget, reason: 'thanh toán thực tế');
    expect(find.text('250 Xu → còn 200 Xu'), findsOneWidget);

    await tester.tap(find.text('Xác nhận mở (50 Xu)'));
    await _settle(tester);

    expect(h.results.single?.voucherCode, 'GIAM50XU');
    expect(h.container.read(aiChatLauncherSuppressionProvider), 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('mã sai: báo lỗi, giá giữ nguyên', (tester) async {
    await _pump(tester);

    await tester.enterText(find.byType(TextField), 'SAI');
    await tester.tap(find.text('Áp dụng'));
    await _settle(tester);

    expect(find.text('Mã không tồn tại.'), findsOneWidget);
    expect(find.text('Xác nhận mở (100 Xu)'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('bỏ mã đã áp: quay lại giá gốc', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField), 'GIAM50XU');
    await tester.tap(find.text('Áp dụng'));
    await _settle(tester);

    await tester.tap(find.bySemanticsLabel('Bỏ mã ưu đãi'));
    await _settle(tester);

    expect(find.text('Mã GIAM50XU:'), findsNothing);
    expect(find.text('Xác nhận mở (100 Xu)'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('không đủ Xu: báo thiếu và nút dẫn sang nạp Xu', (tester) async {
    final h = await _pump(tester, balance: 30);

    expect(find.text('30 Xu · thiếu 70 Xu'), findsOneWidget);
    await tester.tap(find.text('Nạp thêm Xu để mở'));
    await _settle(tester);

    expect(find.text('TRANG NẠP XU'), findsOneWidget);
    expect(h.results.single, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('đóng bảng không xác nhận gì', (tester) async {
    final h = await _pump(tester);

    await tester.tap(find.text('Đóng'));
    await _settle(tester);

    expect(h.results.single, isNull);
    expect(h.container.read(aiChatLauncherSuppressionProvider), 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('bàn phím trượt lên không dựng lại thẻ giá, số dư và nút', (
    tester,
  ) async {
    await _pump(tester);
    final rebuilt = <String>{};
    debugOnRebuildDirtyWidget = (element, builtOnce) {
      rebuilt.add(element.widget.runtimeType.toString());
    };
    addTearDown(() => debugOnRebuildDirtyWidget = null);

    for (var i = 1; i <= 5; i++) {
      tester.view.viewInsets = FakeViewPadding(bottom: 120.0 * i);
      await tester.pump(const Duration(milliseconds: 16));
    }
    addTearDown(tester.view.resetViewInsets);

    expect(rebuilt, contains('_KeyboardInset'));
    expect(
      rebuilt.intersection({
        'UnlockPriceCard',
        'UnlockBalanceBar',
        'HeritageCapsButton',
        'HeritageSheetFrame',
      }),
      isEmpty,
      reason: 'chỉ lớp chừa chỗ bàn phím được dựng lại: $rebuilt',
    );
    debugOnRebuildDirtyWidget = null;
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('màn thấp: nội dung cuộn được, không tràn', (tester) async {
    await _pump(tester, height: 460);
    expect(tester.takeException(), isNull);
    expect(find.text('Hoặc Nâng VIP Mở Không Giới Hạn'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
