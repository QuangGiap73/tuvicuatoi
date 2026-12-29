import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/result/kd_board_table.dart';

import 'kd_cast_flow_fakes.dart' show expectAccessible;
import 'kd_fixtures.dart';

Future<void> _pump(
  WidgetTester tester, {
  String fixture = 'cast_one_moving',
  Size size = const Size(390, 1000),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  await tester.pumpWidget(
    ProviderScope(
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: KdBoardTable(cast: KdCast.fromBody(kdFixture(fixture))),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('tiêu đề cột: Lục Thú tách khỏi Lục Thân', (tester) async {
    await _pump(tester);
    for (final t in ['HÀO', 'LỤC THÚ', 'LỤC THÂN', 'TƯỢNG', 'VỊ']) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    expect(find.text('LỤC THẦN'), findsNothing, reason: 'tên cũ dễ nhầm');
    await _unmount(tester);
  });

  testWidgets('mỗi hàng hiện Lục Thân, Can Chi và hành ở dòng dưới', (
    tester,
  ) async {
    await _pump(tester);
    // Quẻ mẫu: hào 1 là Tử Tôn Giáp Tý Thủy.
    expect(find.text('Tử Tôn'), findsWidgets);
    expect(find.textContaining('Giáp Tý · Thủy'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('Thế và Ứng là nhãn, chú giải nằm dưới bảng', (tester) async {
    await _pump(tester);
    expect(
      find.text('Thế'),
      findsNWidgets(2),
      reason: 'một ở hàng, một chú giải',
    );
    expect(find.text('Ứng'), findsNWidgets(2));
    expect(find.text('bản thân'), findsOneWidget);
    expect(find.text('đối phương'), findsOneWidget);
    expect(find.textContaining('Chạm vào một hào để xem'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('hào động có dòng "Biến:" ngay dưới', (tester) async {
    await _pump(tester);
    expect(find.textContaining('Biến:'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('nút "Cách đọc" mở bảng giải nghĩa, "Đóng" thì tắt', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Cách đọc bảng Lục Hào'), findsNothing);
    await tester.tap(find.text('Cách đọc'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Cách đọc bảng Lục Hào'), findsOneWidget);
    for (final t in [
      'Lục Thú',
      'Lục Thân',
      'Can Chi · Hành',
      'Thế · Ứng',
      'KV · Không Vong',
      'Hào động',
    ]) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    await tester.tap(find.text('Đóng'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Cách đọc bảng Lục Hào'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('chạm một hào vẫn mở chi tiết hào', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('H3'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Lục Thần'), findsWidgets);
    await _unmount(tester);
  });

  testWidgets('KV chỉ hiện ở chú giải khi quẻ có hào Không Vong', (
    tester,
  ) async {
    await _pump(tester);
    final cast = KdCast.fromBody(kdFixture('cast_one_moving'));
    final hasKv = cast.boardLines.any((l) => l.isTuanKhong);
    expect(
      find.text('Không Vong (hào rỗng)'),
      hasKv ? findsOneWidget : findsNothing,
    );
    await _unmount(tester);
  });

  for (final c in [(288.0, 1.6), (320.0, 1.6), (360.0, 1.15), (412.0, 1.0)]) {
    testWidgets(
      'không tràn ở ${c.$1.toInt()}px, chữ ${c.$2}×, kể cả bảng "Cách đọc"',
      (tester) async {
        await _pump(tester, size: Size(c.$1, 760), textScale: c.$2);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.text('Cách đọc'));
        await tester.tap(find.text('Cách đọc'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
        await _unmount(tester);
      },
    );
  }

  testWidgets('chữ lớn / màn hẹp: xếp tầng, không còn hàng tiêu đề cột', (
    tester,
  ) async {
    await _pump(tester, size: const Size(320, 900), textScale: 1.6);
    expect(find.text('LỤC THÚ'), findsNothing);
    // Vẫn đủ thông tin mỗi hào.
    expect(find.text('H6'), findsOneWidget);
    expect(find.textContaining('Giáp Tý · Thủy'), findsOneWidget);
    expect(find.text('Cách đọc'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('màn thường: có hàng tiêu đề cột, không xếp tầng', (
    tester,
  ) async {
    await _pump(tester, size: const Size(412, 900));
    expect(find.text('LỤC THÚ'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('trợ năng: vùng chạm 48px và nhãn đọc màn hình đạt chuẩn', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    await expectAccessible(tester);
    expect(
      find.bySemanticsLabel(RegExp('^Hào 3, .*Chạm để xem chi tiết')),
      findsOneWidget,
    );
    handle.dispose();
    await _unmount(tester);
  });
}
