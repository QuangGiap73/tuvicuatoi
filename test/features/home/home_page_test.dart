import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/widgets/heritage/heritage_icon.dart';
import 'package:tuvicuatoi/features/home/domain/home_hero_content.dart';
import 'package:tuvicuatoi/features/home/domain/home_rhythm.dart';
import 'package:tuvicuatoi/features/home/presentation/widgets/home_header.dart';

import 'home_test_harness.dart';

Future<void> _pumpHome(WidgetTester tester, List<dynamic> overrides) async {
  tester.view.physicalSize = const Size(390 * 2, 1500 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(homeApp(overrides: overrides.cast()));
  // Để các Future giả lập (lịch, bài viết, thông báo) hoàn tất.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

/// Gỡ cây widget để huỷ Timer của đồng hồ Trang chủ trước khi test kết thúc.
Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
}

void main() {
  testWidgets('hiển thị dữ liệu thật: tên, âm lịch, Xu, bài nổi bật', (
    tester,
  ) async {
    await _pumpHome(tester, homeOverrides(session: fakeSession()));

    expect(find.textContaining('Chào Tùng'), findsOneWidget);
    expect(find.textContaining('12/11 ÂL'), findsOneWidget);
    expect(find.text('1.250'), findsOneWidget);
    expect(find.text('5 TRỤ CỘT DI SẢN'), findsOneWidget);
    for (final name in [
      'Tử Vi Đẩu Số',
      'Tuệ Chỉ AI',
      'Kinh Dịch',
      'Phong Thủy',
      'Giấc Mơ',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('Lá số của bạn'), findsOneWidget);
    expect(find.textContaining('Cung Mệnh là gì'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('khách: chào "bạn", nút Đăng nhập thay chip Xu', (tester) async {
    await _pumpHome(tester, homeOverrides());

    expect(find.textContaining('Chào bạn'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsOneWidget);
    expect(find.text('Lập lá số Tử Vi'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('bấm avatar mở menu bên như cũ', (tester) async {
    await _pumpHome(tester, homeOverrides(session: fakeSession()));

    await tester.tap(find.byType(HomeAvatar));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Lập lá số'), findsWidgets);
    expect(find.text('Đăng xuất'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('chạm nút tròn đổi nhịp hiển thị của thẻ Hero', (tester) async {
    await _pumpHome(tester, homeOverrides(session: fakeSession()));

    await tester.tap(find.bySemanticsLabel('Xem nhịp trưa'));
    await tester.pump();
    expect(
      find.text(HomeHeroContent.of(HomeRhythm.noon).title),
      findsOneWidget,
    );
    expect(find.text('NHỊP TRƯA · 10:30 – 18:00'), findsOneWidget);
    expect(find.text('Lắc 3 đồng xu'), findsWidgets);

    await tester.tap(find.bySemanticsLabel('Xem nhịp sáng'));
    await tester.pump();
    expect(
      find.text(HomeHeroContent.of(HomeRhythm.morning).title),
      findsOneWidget,
    );
    expect(find.text('Thu âm giấc mơ'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('API lịch lỗi: trang vẫn dựng, không hiện âm lịch', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      homeOverrides(
        session: fakeSession(),
        fortune: FakeFortuneRepository(fail: true),
      ),
    );

    expect(find.textContaining('Chào Tùng'), findsOneWidget);
    expect(find.textContaining('ÂL'), findsNothing);
    expect(find.text('5 TRỤ CỘT DI SẢN'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('API bài viết lỗi: ẩn mục Cổ Thư thay vì hiện khung trống', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      homeOverrides(session: fakeSession(), emptyArticles: true),
    );

    expect(find.text('Góc Cổ Thư & Cẩm Nang'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('chấm đỏ chuông chỉ hiện khi có thông báo chưa đọc', (
    tester,
  ) async {
    await _pumpHome(tester, homeOverrides(session: fakeSession(), unread: 0));
    expect(find.bySemanticsLabel('Thông báo'), findsOneWidget);
    await _unmount(tester);

    await _pumpHome(tester, homeOverrides(session: fakeSession(), unread: 3));
    expect(find.bySemanticsLabel('Thông báo, có tin chưa đọc'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('icon SVG dùng chung được dựng', (tester) async {
    await _pumpHome(tester, homeOverrides(session: fakeSession()));
    expect(find.byType(HeritageIcon), findsWidgets);
    await _unmount(tester);
  });
}
