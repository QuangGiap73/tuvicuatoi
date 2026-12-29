import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/horoscope/data/chart_repository.dart';
import 'package:tuvicuatoi/features/horoscope/domain/saved_chart.dart';
import 'package:tuvicuatoi/features/horoscope/presentation/somenh_page.dart';

import 'package:tuvicuatoi/features/palm/data/palm_repository.dart';

import 'package:tuvicuatoi/features/kinh_dich/data/kinh_dich_repository.dart';

import '../daily_fortune/daily_page_harness.dart';
import '../kinh_dich/kd_cast_flow_fakes.dart';
import '../palm/palm_fakes.dart';

SavedChart _chart(String id, String name, String menh) => SavedChart(
  id: id,
  name: name,
  gender: 'Nam',
  solarDate: '15/08/1995',
  lunarDate: '',
  createdAt: '',
  menh: menh,
);

List<Override> _overrides({
  bool signedIn = true,
  List<SavedChart>? charts,
  FakePalmRepository? palm,
  FakeKdRepo? kd,
}) => [
  authControllerProvider.overrideWith(
    () => FakeAuth(signedIn ? fakeSession() : null),
  ),
  palmRepositoryProvider.overrideWithValue(palm ?? FakePalmRepository()),
  kinhDichRepositoryProvider.overrideWithValue(kd ?? FakeKdRepo()),
  chartRepositoryProvider.overrideWithValue(
    FakeChartRepository(
      charts ??
          [_chart('1', 'Lá số Tùng', 'Kim'), _chart('2', 'Lá số Mẹ', 'Hỏa')],
    ),
  ),
];

Future<GoRouter> _pump(WidgetTester tester, List<Override> overrides) async {
  tester.view.physicalSize = const Size(390 * 2, 1700 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: SoMenhPage()),
      ),
      GoRoute(
        path: AppRoute.createChart,
        builder: (_, _) => const Scaffold(body: Text('FORM TAO LA SO')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
  return router;
}

Future<void> _unmount(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox());

void main() {
  testWidgets('đã đăng nhập: hồ sơ 1/5 trụ, Cố Vấn AI, kho có lá số thật', (
    tester,
  ) async {
    await _pump(tester, _overrides());

    expect(find.text('Sổ Mệnh & Cố Vấn AI'), findsOneWidget);
    expect(find.text('Bản Mệnh Của Tùng'), findsOneWidget);
    expect(find.text('1 / 5 trụ'), findsOneWidget);
    expect(find.text('Đã kết nối 1/5 trụ'), findsOneWidget);
    expect(find.text('Tử Vi'), findsWidgets);
    expect(find.text('+ Quét Tay'), findsOneWidget);
    expect(find.text('+ Gieo Quẻ'), findsOneWidget);
    expect(find.text('Tùng'), findsOneWidget);
    expect(find.text('Mẹ'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('có lần quét tay: tiến độ 2/5, thẻ Tuệ Chỉ hiện trong kho', (
    tester,
  ) async {
    final palm = FakePalmRepository()
      ..historyItems = [palmSummary('p1', title: 'Tay trái của tôi')];
    await _pump(tester, _overrides(palm: palm));

    expect(find.text('2 / 5 trụ'), findsOneWidget);
    expect(find.text('+ Quét Tay'), findsNothing);
    expect(find.text('Tay trái của tôi'), findsOneWidget);
    expect(find.textContaining('Tay trái · Tiên Thiên'), findsOneWidget);
    expect(find.text('Mở một phần'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('chip Chỉ Tay chỉ hiện lần quét; chưa có thì mời quét', (
    tester,
  ) async {
    final palm = FakePalmRepository()
      ..historyItems = [palmSummary('p1', title: 'Tay trái của tôi')];
    await _pump(tester, _overrides(palm: palm));

    await tester.ensureVisible(find.text('Chỉ Tay'));
    await tester.tap(find.text('Chỉ Tay'));
    await tester.pump();
    expect(find.text('Tay trái của tôi'), findsOneWidget);
    expect(find.text('Tùng'), findsNothing);
    await _unmount(tester);

    await _pump(tester, _overrides());
    await tester.ensureVisible(find.text('Chỉ Tay'));
    await tester.tap(find.text('Chỉ Tay'));
    await tester.pump();
    expect(find.text('Chưa có lần quét nào'), findsOneWidget);
    expect(find.text('Quét tay'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('tìm kiếm lọc danh sách lá số', (tester) async {
    await _pump(tester, _overrides());

    await tester.enterText(find.byType(TextField), 'mẹ');
    await tester.pump(
      const Duration(milliseconds: 300),
    ); // qua thời gian chờ gõ

    expect(find.text('Mẹ'), findsOneWidget);
    expect(find.text('Tùng'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Không tìm thấy'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('nút xoá chỉ hiện khi có chữ và bỏ lọc ngay', (tester) async {
    await _pump(tester, _overrides());
    expect(find.byTooltip('Xoá từ khoá'), findsNothing);

    await tester.enterText(find.byType(TextField), 'mẹ');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Tùng'), findsNothing);
    expect(find.byTooltip('Xoá từ khoá'), findsOneWidget);

    await tester.tap(find.byTooltip('Xoá từ khoá'));
    await tester.pump(); // không chờ độ trễ gõ

    expect(find.text('Tùng'), findsOneWidget);
    expect(find.text('Mẹ'), findsOneWidget);
    expect(find.byTooltip('Xoá từ khoá'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('chip trụ chưa có dữ liệu (Phong Thủy) báo sắp ra mắt', (
    tester,
  ) async {
    await _pump(tester, _overrides());

    await tester.ensureVisible(find.text('Sổ Quẻ'));
    await tester.pump();
    await tester.drag(find.text('Sổ Quẻ'), const Offset(-300, 0));
    await tester.pump();
    await tester.tap(find.text('Phong Thủy').last);
    await tester.pump();

    expect(find.text('Phong Thủy sắp ra mắt'), findsOneWidget);
    expect(find.text('Lá số Tùng'), findsNothing);

    await tester.drag(find.text('Phong Thủy').last, const Offset(600, 0));
    await tester.pump();
    await tester.tap(find.text('Tất cả'));
    await tester.pump();
    expect(find.text('Tùng'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('khách: mời đăng nhập, tiến độ 0/5', (tester) async {
    await _pump(tester, _overrides(signedIn: false));

    expect(find.text('Bản Mệnh Của Bạn'), findsOneWidget);
    expect(find.text('0 / 5 trụ'), findsOneWidget);
    expect(find.text('Đăng nhập để lưu trữ trọn đời'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('đã đăng nhập chưa có lá số: gợi ý lập lá số', (tester) async {
    await _pump(tester, _overrides(charts: const []));

    expect(find.text('Chưa có lá số nào'), findsOneWidget);
    expect(find.text('+ Lập Lá Số'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('"+ Lập mới" mở form lập lá số', (tester) async {
    await _pump(tester, _overrides());

    await tester.tap(find.text('+ Lập mới'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('FORM TAO LA SO'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('"Mở Chat" khi chưa đăng nhập hỏi đăng nhập', (tester) async {
    await _pump(tester, _overrides(signedIn: false));

    await tester.ensureVisible(find.text('Mở Chat'));
    await tester.tap(find.text('Mở Chat'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('Đăng nhập để hỏi Tử Vi AI'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('có quẻ đã lưu: tiến độ tăng, thẻ quẻ hiện trong kho', (
    tester,
  ) async {
    final kd = FakeKdRepo()
      ..journal.addAll([
        fakeReading('q1', question: 'Có nên nhận việc mới?', interpreted: true),
        fakeReading('q2', question: 'Mua nhà năm nay được không?'),
      ]);
    await _pump(tester, _overrides(kd: kd));

    expect(find.text('2 / 5 trụ'), findsOneWidget);
    expect(find.text('+ Gieo Quẻ'), findsNothing);
    expect(find.text('Có nên nhận việc mới?'), findsOneWidget);
    expect(find.text('Mua nhà năm nay được không?'), findsOneWidget);
    expect(find.text('Đã luận giải'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('chip Sổ Quẻ chỉ hiện quẻ; chưa có thì mời gieo quẻ', (
    tester,
  ) async {
    await _pump(tester, _overrides());
    await tester.ensureVisible(find.text('Sổ Quẻ'));
    await tester.pump();
    await tester.tap(find.text('Sổ Quẻ'));
    await tester.pump();

    expect(find.text('Chưa có quẻ nào trong sổ'), findsOneWidget);
    expect(find.text('Gieo quẻ'), findsOneWidget);
    expect(find.text('Lá số Tùng'), findsNothing);
    await _unmount(tester);
  });
}
