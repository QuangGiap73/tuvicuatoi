import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'daily_page_harness.dart';

Future<void> _pump(WidgetTester tester, List<dynamic> overrides) async {
  tester.view.physicalSize = const Size(390 * 2, 1700 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(dailyApp(overrides.cast()));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// Gỡ cây widget để huỷ Timer của đồng hồ dùng chung trước khi test kết thúc.
Future<void> _unmount(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox());

void main() {
  testWidgets(
    'khách: lịch + giờ Hoàng Đạo hiển thị, vận cá nhân mời đăng nhập',
    (tester) async {
      await _pump(tester, dailyOverrides());

      expect(find.text('Lịch & Vận Hôm Nay'), findsOneWidget);
      expect(find.text('Hôm nay'), findsOneWidget);
      expect(find.text('Vận Cá Nhân'), findsOneWidget);
      expect(find.text('Lịch Vạn Niên'), findsOneWidget);
      expect(find.text('Xem vận khí riêng của bạn'), findsOneWidget);
      expect(find.text('3 Giờ Hoàng Đạo'), findsOneWidget);
      expect(find.text('Sửu · 01–03'), findsOneWidget);
      expect(find.text('Tý · 23–01'), findsNothing);
      expect(find.textContaining('Đăng nhập để điểm danh'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets('thanh ngày có 7 ô; chạm ô khác tải lại dữ liệu ngày đó', (
    tester,
  ) async {
    final repo = FakeFortuneRepository();
    await _pump(tester, dailyOverrides(fortune: repo));
    final before = repo.calendarDates.length;
    final today = DateTime.now();
    final target = today.weekday == DateTime.sunday
        ? today.subtract(const Duration(days: 1))
        : today.add(const Duration(days: 1));

    await tester.tap(
      find.bySemanticsLabel(
        RegExp('^[^,]+ ${target.day} tháng ${target.month}, âm lịch'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(repo.calendarDates.length, before + 1);
    expect(repo.calendarDates.last.day, target.day);
    await _unmount(tester);
  });

  testWidgets(
    'đã đăng nhập có lá số: hiện điểm vận khí, Tứ Hóa và 4 lời khuyên',
    (tester) async {
      final repo = FakeFortuneRepository();
      await _pump(
        tester,
        dailyOverrides(
          session: fakeSession(),
          fortune: repo,
          charts: [fakeChart()],
        ),
      );

      expect(repo.personalDates, isNotEmpty);
      expect(find.text('84'), findsOneWidget);
      expect(find.textContaining('THƯỢNG CÁT'), findsOneWidget);
      expect(
        find.textContaining('Hóa Lộc Thiên Đồng chiếu Tài Bạch'),
        findsWidgets,
      );
      expect(find.text('Công Việc'), findsOneWidget);
      expect(find.text('Tài Lộc'), findsOneWidget);
      expect(find.text('Tình Cảm'), findsOneWidget);
      expect(find.text('Sức Khỏe'), findsOneWidget);
      expect(find.text('Hỏi AI Ngày'), findsOneWidget);
      expect(find.text('Lá số: Tùng'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets('đã đăng nhập nhưng chưa có lá số: gợi ý lập lá số', (
    tester,
  ) async {
    await _pump(tester, dailyOverrides(session: fakeSession()));

    expect(find.text('Bạn chưa có lá số'), findsOneWidget);
    expect(find.text('Lập lá số'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('chuyển sang Lịch Vạn Niên hiện Trực, Tú, nên/kiêng', (
    tester,
  ) async {
    await _pump(tester, dailyOverrides());

    await tester.tap(find.text('Lịch Vạn Niên'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(find.textContaining('Kỷ Tỵ · Đại Lâm Mộc'), findsOneWidget);
    expect(find.text('Trực Chấp (Hoàng Đạo)'), findsOneWidget);
    expect(find.text('Sao Dực'), findsOneWidget);
    expect(find.textContaining('Xây dựng, Trồng trọt'), findsOneWidget);
    expect(find.textContaining('Mở kho xuất tiền'), findsOneWidget);
    expect(find.text('Đông Bắc'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('nút xem đủ 12 canh giờ', (tester) async {
    await _pump(tester, dailyOverrides());

    await tester.ensureVisible(find.text('Xem đủ 12 canh giờ'));
    await tester.tap(find.text('Xem đủ 12 canh giờ'));
    await tester.pump();

    expect(find.text('12 Canh Giờ'), findsOneWidget);
    expect(find.text('Tý · 23–01'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('điểm danh: chạm ô ngày hiện tại gọi API và báo kết quả', (
    tester,
  ) async {
    final wallet = FakeWalletRepository();
    await _pump(tester, dailyOverrides(session: fakeSession(), wallet: wallet));

    expect(find.text('Điểm Danh 7 Ngày'), findsOneWidget);
    expect(find.text('Chuỗi: 3 / 7 ngày'), findsOneWidget);
    final cell = find.bySemanticsLabel(RegExp('Ngày 4, chạm để điểm danh'));
    await tester.ensureVisible(cell);
    await tester.tap(cell);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(wallet.checkIns, 1);
    await _unmount(tester);
  });

  testWidgets('API lỗi: có thông báo và nút thử lại, không crash', (
    tester,
  ) async {
    await _pump(
      tester,
      dailyOverrides(fortune: FakeFortuneRepository(fail: true)),
    );

    expect(find.text('Chưa tải được dữ liệu ngày'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    await _unmount(tester);
  });
}
