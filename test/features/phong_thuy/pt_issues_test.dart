import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/core/theme/mystic_theme.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/phong_thuy/data/phong_thuy_repository.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_loan_dau.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/pages/pt_hub_page.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_analysis_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_hub_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_loan_dau_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/state/pt_hub_state.dart';

import 'pt_fake_repository.dart';

class _Guest extends AuthController {
  @override
  Future<AuthSession?> build() async => null;
}

Future<FakePtRepository> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 3600),
  double scale = 1,
  int failures = 0,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final repo = FakePtRepository()..failures = failures;
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const PtHubPage(initialPart: PtHubPart.loanDau),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(_Guest.new),
        phongThuyRepositoryProvider.overrideWithValue(repo),
        ptAnalyzeDebounceProvider.overrideWithValue(Duration.zero),
      ],
      child: MediaQuery(
        data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
        child: MaterialApp.router(
          theme: MysticTheme.dark,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return repo;
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(PtHubPage)));

Finder _card(String code) => find.byKey(ValueKey('pt-issue-$code'));

Finder _filter(String name) => find.byKey(ValueKey('pt-issue-filter-$name'));

Finder _inScore(String text) => find.descendant(
  of: find.byKey(const ValueKey('pt-issue-score')),
  matching: find.textContaining(text, findRichText: true),
);

int _cardsShown() =>
    ptLoanDauItems.where((i) => _card(i.code).evaluate().isNotEmpty).length;

void main() {
  test('mã đã chọn theo thứ tự danh sách; điểm thấp nhất 20', () {
    expect(ptLoanDauOrdered({'LD_HANH_LANG_DAM', 'LD_XUYEN_TAM', 'LA'}), [
      'LD_XUYEN_TAM',
      'LD_HANH_LANG_DAM',
    ]);
    expect(ptLoanDauScore(const {}), 100);
    expect(ptLoanDauScore(ptLoanDauItems.map((i) => i.code)), 20);
  });

  testWidgets('tích lỗi: hiện cách xử lý, điểm đổi, gửi kèm khi phân tích', (
    tester,
  ) async {
    final repo = await _pump(tester);
    expect(find.text('Kiểm Tra 12 Lỗi Bố Cục Nhà Ở'), findsOneWidget);
    expect(_cardsShown(), 12);
    expect(_inScore('100 / 100'), findsOneWidget);
    expect(find.text('0/12 lỗi'), findsOneWidget);
    expect(find.textContaining('Bỏ chọn'), findsNothing);
    expect(find.textContaining('Cách xử lý', findRichText: true), findsNothing);
    expect(repo.requests.last.loanDauIssueCodes, isEmpty);

    await _tap(tester, _card('LD_XUYEN_TAM'));
    expect(
      find.textContaining('Đặt bình phong', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Trừ 15 điểm thoáng sáng'), findsOneWidget);
    expect(_inScore('85 / 100'), findsOneWidget);
    expect(find.text('1/12 lỗi'), findsOneWidget);
    expect(
      find.text('Điểm độ thoáng sáng: 85 / 100 · 1/12 lỗi'),
      findsOneWidget,
    );
    expect(repo.requests.last.loanDauIssueCodes, ['LD_XUYEN_TAM']);
    expect(repo.requests.last.toJson()['loanDauIssueCodes'], ['LD_XUYEN_TAM']);

    await _tap(tester, _card('LD_DOI_CUA'));
    expect(_inScore('77 / 100'), findsOneWidget);
    expect(repo.requests.last.loanDauIssueCodes, [
      'LD_XUYEN_TAM',
      'LD_DOI_CUA',
    ]);

    await _tap(tester, _card('LD_XUYEN_TAM'));
    expect(_inScore('92 / 100'), findsOneWidget);
    expect(repo.requests.last.loanDauIssueCodes, ['LD_DOI_CUA']);

    await _tap(tester, find.text('Bỏ chọn (1)'));
    expect(_inScore('100 / 100'), findsOneWidget);
    expect(repo.requests.last.loanDauIssueCodes, isEmpty);
    await _unmount(tester);
  });

  testWidgets('tích lỗi đầu tiên không đẩy danh sách nhảy đi', (tester) async {
    await _pump(tester);
    double top() => tester.getTopLeft(_card('LD_XUYEN_TAM')).dy;
    final before = top();
    await _tap(tester, _card('LD_XUYEN_TAM'));
    expect(top(), before);
    await _tap(tester, _card('LD_XUYEN_TAM'));
    expect(top(), before);
    await _unmount(tester);
  });

  testWidgets('lọc theo nhóm và "Đã chọn"', (tester) async {
    await _pump(tester);
    expect(find.text('Cửa & Gió (4)'), findsOneWidget);
    expect(find.text('Bếp & Nhà vệ sinh (3)'), findsOneWidget);
    expect(find.text('Ngủ & Bàn (5)'), findsOneWidget);

    await _tap(tester, _filter('kitchenWc'));
    expect(_cardsShown(), 3);
    expect(_card('LD_BEP_WC'), findsOneWidget);
    await _tap(tester, _filter('bedDesk'));
    expect(_cardsShown(), 5);
    await _tap(tester, _filter('doorWind'));
    expect(_cardsShown(), 4);

    await _tap(tester, _filter('selected'));
    expect(_cardsShown(), 0);
    expect(find.textContaining('Bạn chưa đánh dấu lỗi'), findsOneWidget);
    await _tap(tester, find.text('Xem toàn bộ 12 tiêu chí'));
    expect(_cardsShown(), 12);

    await _tap(tester, _card('LD_BEP_WC'));
    await _tap(tester, _card('LD_XA_NGANG'));
    await _tap(tester, _filter('selected'));
    expect(find.text('Đã chọn (2)'), findsOneWidget);
    expect(_cardsShown(), 2);
    await _tap(tester, _card('LD_BEP_WC'));
    expect(_cardsShown(), 1);
    await _unmount(tester);
  });

  testWidgets('lỗi đã tích giữ khi đổi phần; nút sang Tư Vấn', (tester) async {
    await _pump(tester);
    await _tap(tester, _card('LD_THIEU_SANG'));
    await _tap(tester, find.text('Nhận Tư Vấn Kiến Trúc Đời Thường →'));
    expect(find.text('Tư Vấn Đời Thường'), findsOneWidget);
    await _tap(tester, find.text('4. Lỗi'));
    expect(_inScore('85 / 100'), findsOneWidget);
    expect(_container(tester).read(ptLoanDauProvider), {'LD_THIEU_SANG'});
    await _unmount(tester);
  });

  testWidgets('Chuyên sâu dùng lời cổ học', (tester) async {
    await _pump(tester);
    expect(find.textContaining('Tạo gió lùa mạnh'), findsOneWidget);
    _container(
      tester,
    ).read(ptViewSettingsProvider.notifier).setMode(PtViewMode.researcher);
    await tester.pump();
    expect(
      find.text('Kiểm Tra 12 Lỗi Hình Thế Loan Đầu Đô Thị'),
      findsOneWidget,
    );
    expect(find.textContaining('Xuyên Đường Sát'), findsOneWidget);
    expect(find.textContaining('Tạo gió lùa mạnh'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('mất mạng vẫn tích và chấm điểm được', (tester) async {
    await _pump(tester, failures: 99);
    await _tap(tester, _card('LD_WC_TRUNG_TAM'));
    expect(_inScore('85 / 100'), findsOneWidget);
    await _unmount(tester);
  });

  for (final width in [288.0, 360.0, 412.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('không tràn ở rộng ${width.toInt()}, chữ ×$scale', (
        tester,
      ) async {
        await _pump(tester, size: Size(width, 9000), scale: scale);
        for (final item in ptLoanDauItems) {
          await _tap(tester, _card(item.code));
        }
        expect(_inScore('20 / 100'), findsOneWidget);
        _container(
          tester,
        ).read(ptViewSettingsProvider.notifier).setMode(PtViewMode.researcher);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
        await _unmount(tester);
      });
    }
  }
}
