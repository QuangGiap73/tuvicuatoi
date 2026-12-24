import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/ai_chat/presentation/state/ai_chat_launcher_suppression.dart';
import 'package:tuvicuatoi/features/daily_fortune/presentation/widgets/daily_chart_picker.dart';
import 'package:tuvicuatoi/features/horoscope/domain/saved_chart.dart';

import 'daily_page_harness.dart';

SavedChart _chart(String id, String name, String menh) => SavedChart(
  id: id,
  name: name,
  gender: 'Nam',
  solarDate: '1995-08-15',
  lunarDate: '',
  createdAt: '',
  menh: menh,
  chartData: const {
    'palaces': {'menh': {}},
  },
);

Future<void> _pump(WidgetTester tester, FakeFortuneRepository repo) async {
  tester.view.physicalSize = const Size(390 * 2, 1700 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    dailyApp(
      dailyOverrides(
        session: fakeSession(),
        fortune: repo,
        charts: [
          _chart('c1', 'Lá số Tùng', 'Kiếm Phong Kim'),
          _chart('c2', 'Lá số Lan', 'Sơn Đầu Hỏa'),
          _chart('c3', 'Lá số Minh', 'Đại Lâm Mộc'),
        ],
      ),
    ),
  );
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.byType(DailyChartChip));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('bảng chọn lá số theo khung v15, đánh dấu lá đang xem', (
    tester,
  ) async {
    await _pump(tester, FakeFortuneRepository());
    await _openSheet(tester);

    expect(find.text('Chọn lá số xem vận hạn'), findsOneWidget);
    expect(find.text('Đóng'), findsOneWidget);
    expect(find.text('Tùng'), findsWidgets);
    expect(find.text('Lan'), findsOneWidget);
    expect(find.text('Minh'), findsOneWidget);
    expect(find.text('Sơn Đầu Hỏa'), findsOneWidget);
    expect(find.text('Đang xem'), findsOneWidget);
    expect(find.text('Lập lá số mới'), findsOneWidget);
    // Nút AI nổi bị ẩn khi bảng mở.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DailyChartChip)),
    );
    expect(container.read(aiChatLauncherSuppressionProvider), greaterThan(0));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('chọn lá số khác tải lại vận hạn và nhả nút AI', (tester) async {
    final repo = FakeFortuneRepository();
    await _pump(tester, repo);
    final before = repo.personalDates.length;
    await _openSheet(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DailyChartChip)),
    );

    await tester.tap(find.text('Lan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Chọn lá số xem vận hạn'), findsNothing);
    expect(find.text('Lá số: Lan'), findsOneWidget);
    expect(repo.personalDates.length, greaterThan(before));
    expect(container.read(aiChatLauncherSuppressionProvider), 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('nút Đóng đóng bảng, giữ nguyên lá số', (tester) async {
    await _pump(tester, FakeFortuneRepository());
    await _openSheet(tester);

    await tester.tap(find.text('Đóng'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Chọn lá số xem vận hạn'), findsNothing);
    expect(find.text('Lá số: Tùng'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
