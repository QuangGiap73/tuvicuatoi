import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/widgets/heritage/heritage_caps_button.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast_request.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_cast_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/cast/kd_yarrow_stage.dart';
import 'kd_cast_flow_fakes.dart';
import 'kd_cast_room_harness.dart';

void main() {
  group('Mai Hoa', () {
    testWidgets('theo giờ: hiện giờ âm lịch, không có bảng hào, lập quẻ ngay', (
      tester,
    ) async {
      await roomPump(tester);
      await tester.tap(find.text('Mai Hoa'));
      await tester.pump();
      expect(find.text('MAI HOA DỊCH SỐ'), findsOneWidget);
      expect(find.text('Giờ Tỵ'), findsOneWidget);
      expect(find.textContaining('Năm Bính Ngọ'), findsOneWidget);
      expect(find.text('Đã lập 0/6 hào'), findsNothing);
      await tester.tap(find.text('Lập quẻ Mai Hoa'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(roomRepo.castRequests, hasLength(1));
      expect(roomRepo.castRequests.single.method, KdMethod.maiHoaTime);
      expect(find.text('Lá Quẻ & Luận Giải'), findsOneWidget);
      await roomUnmount(tester);
    });

    testWidgets('theo số: nút chỉ chạy khi đủ hai số hợp lệ', (tester) async {
      await roomPump(tester);
      await tester.tap(find.text('Mai Hoa'));
      await tester.pump();
      await tester.tap(find.text('Theo số'));
      await tester.pump();
      expect(find.text('Số thứ nhất'), findsOneWidget);
      expect(find.text('Số thứ hai'), findsOneWidget);
      expect(find.text('Số thứ ba (tùy chọn)'), findsOneWidget);

      Future<void> submit() async {
        await tester.tap(find.text('Lập quẻ Mai Hoa'), warnIfMissed: false);
        await tester.pump();
      }

      await submit();
      expect(roomRepo.castRequests, isEmpty, reason: 'chưa nhập số nào');

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(1), '18');
      await submit();
      expect(roomRepo.castRequests, isEmpty, reason: 'mới một số');

      await tester.enterText(fields.at(2), '2a6'); // chỉ nhận chữ số → 26
      await tester.enterText(fields.at(3), '5');
      await submit();
      await tester.pump(const Duration(milliseconds: 500));
      final r = roomRepo.castRequests.single;
      expect(r.method, KdMethod.maiHoaNumbers);
      expect([r.firstNumber, r.secondNumber, r.thirdNumber], [18, 26, 5]);
      await roomUnmount(tester);
    });

    testWidgets('đổi sang cách khác rồi quay lại: số đã nhập vẫn còn', (
      tester,
    ) async {
      await roomPump(tester);
      await tester.tap(find.text('Mai Hoa'));
      await tester.pump();
      await tester.tap(find.text('Theo số'));
      await tester.pump();
      await tester.enterText(find.byType(TextField).at(1), '18');
      await tester.tap(find.text('Cỏ Thi'));
      await tester.pump();
      await tester.tap(find.text('Mai Hoa'));
      await tester.pump();
      expect(find.text('18'), findsOneWidget);
      await roomUnmount(tester);
    });
  });

  group('Cỏ Thi', () {
    testWidgets('rút một hào: chia bó rồi ghi hào 9, giải thích phép tính', (
      tester,
    ) async {
      await roomPump(tester);
      await tester.tap(find.text('Cỏ Thi'));
      await tester.pump();
      expect(find.textContaining('ĐẠI DIỄN CỎ THI'), findsOneWidget);
      expect(find.text('Rút cỏ thi · Hào 1'), findsOneWidget);
      expect(find.text('Đã lập 0/6 hào'), findsOneWidget);

      await tester.tap(find.text('Rút cỏ thi · Hào 1'));
      await tester.pump();
      expect(find.text('Đang chia bó…'), findsOneWidget);
      // Nhịp 1 (chia bó) và nhịp 2 (rút que): chưa có hào nào.
      await tester.pump(const Duration(milliseconds: 1000));
      expect(roomContainer.read(kdCastProvider).lines, isEmpty);
      // Nhịp 3: hào hiện to trên sân khấu, chưa vào bảng.
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('Lão Dương · hào động'), findsOneWidget);
      expect(roomContainer.read(kdCastProvider).lines, isEmpty);
      await tester.pump(const Duration(milliseconds: 500));
      expect(roomContainer.read(kdCastProvider).lines, hasLength(1));
      // Xong thì sân khấu trống lại, hào nằm trong bảng.
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Đã lập 1/6 hào'), findsOneWidget);
      expect(find.textContaining('÷ 4 ='), findsOneWidget);
      expect(find.text('Rút cỏ thi · Hào 2'), findsOneWidget);
      await roomUnmount(tester);
    });

    testWidgets('gieo nhanh rồi lập lá quẻ bằng cỏ thi', (tester) async {
      await roomPump(tester);
      await tester.tap(find.text('Cỏ Thi'));
      await tester.pump();
      await tester.tap(find.text('Gieo nhanh 6 hào'));
      await tester.pump();
      await tester.tap(find.text('Lập Lá Quẻ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final r = roomRepo.castRequests.single;
      expect(r.method, KdMethod.yarrowStalks);
      expect(r.lines, hasLength(6));
      expect(find.text('Lá Quẻ & Luận Giải'), findsOneWidget);
      await roomUnmount(tester);
    });

    testWidgets('giảm chuyển động: ghi hào ngay, không chờ hiệu ứng', (
      tester,
    ) async {
      await roomPump(tester, reduceMotion: true);
      await tester.tap(find.text('Cỏ Thi'));
      await tester.pump();
      await tester.tap(find.text('Rút cỏ thi · Hào 1'));
      await tester.pump();
      expect(roomContainer.read(kdCastProvider).lines, hasLength(1));
      await roomUnmount(tester);
    });

    testWidgets('bấm liên tục lúc đang chia bó chỉ ghi một hào', (
      tester,
    ) async {
      await roomPump(tester);
      await tester.tap(find.text('Cỏ Thi'));
      await tester.pump();
      await tester.tap(find.text('Rút cỏ thi · Hào 1'));
      await tester.pump();
      await tester.tap(find.text('Đang chia bó…'), warnIfMissed: false);
      await tester.tap(find.text('Đang chia bó…'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 2100));
      expect(roomContainer.read(kdCastProvider).lines, hasLength(1));
      await roomUnmount(tester);
    });

    testWidgets(
      'chạm sân khấu lúc đang chạy: bỏ qua hiệu ứng, ghi đúng một hào',
      (tester) async {
        await roomPump(tester);
        await tester.tap(find.text('Cỏ Thi'));
        await tester.pump();
        await tester.tap(find.text('Rút cỏ thi · Hào 1'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(roomContainer.read(kdCastProvider).lines, isEmpty);
        final stage = find.byType(KdYarrowStage);
        await tester.tap(stage);
        await tester.pump();
        expect(roomContainer.read(kdCastProvider).lines, hasLength(1));
        // Chạm thêm khi đã xong không ghi thêm hào nào.
        await tester.tap(stage, warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 2200));
        expect(roomContainer.read(kdCastProvider).lines, hasLength(1));
        expect(find.text('Rút cỏ thi · Hào 2'), findsOneWidget);
        await roomUnmount(tester);
      },
    );
  });

  for (final width in [288.0, 320.0, 412.0]) {
    testWidgets('không tràn ở ${width.toInt()}px, chữ lớn 1.6×', (
      tester,
    ) async {
      await roomPump(tester, size: Size(width, 700), textScale: 1.6);
      await roomToss(tester);
      await tester.tap(find.text('Gieo nhanh 6 hào'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await roomUnmount(tester);
    });
  }

  for (final width in [288.0, 320.0, 412.0]) {
    testWidgets('Mai Hoa và Cỏ Thi không tràn ở ${width.toInt()}px, chữ 1.6×', (
      tester,
    ) async {
      await roomPump(tester, size: Size(width, 700), textScale: 1.6);
      Future<void> tap(String label) async {
        final f = find.text(label);
        await tester.ensureVisible(f);
        await tester.pump();
        await tester.tap(f);
        await tester.pump();
      }

      for (final label in ['Mai Hoa', 'Cỏ Thi', '3 Đồng Xu']) {
        await tap(label);
        expect(tester.takeException(), isNull, reason: label);
      }
      await tap('Mai Hoa');
      await tap('Theo số');
      expect(tester.takeException(), isNull, reason: 'theo số');
      await tap('Cỏ Thi');
      await tap('Rút cỏ thi · Hào 1');
      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.takeException(), isNull, reason: 'cỏ thi đang chia');
      await tester.pump(const Duration(milliseconds: 1500));
      await roomUnmount(tester);
    });
  }

  for (final w in [320.0, 360.0, 390.0, 412.0, 432.0]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('hàng nút tab cân hai bên ở ${w.toInt()}px, chữ $scale×', (
        tester,
      ) async {
        await roomPump(tester, size: Size(w, 900), textScale: scale);
        final pills = find.byType(HeritageCapsButton);
        // Gom các nút theo hàng (cùng tọa độ y); mỗi hàng phải cân hai bên và
        // các nút cùng hàng phải rộng bằng nhau.
        final rows = <double, List<Rect>>{};
        for (var i = 0; i < pills.evaluate().length; i++) {
          final button = tester.widget<HeritageCapsButton>(pills.at(i));
          if (button.size != HeritageCapsSize.pill) continue;
          final r = tester.getRect(pills.at(i));
          rows.putIfAbsent(r.top.roundToDouble(), () => []).add(r);
        }
        expect(rows, isNotEmpty);
        for (final row in rows.values) {
          row.sort((a, b) => a.left.compareTo(b.left));
          expect(
            row.first.left,
            moreOrLessEquals(w - row.last.right, epsilon: 1),
            reason: 'lệch trái/phải ở ${w.toInt()}px',
          );
          for (final r in row) {
            expect(r.width, moreOrLessEquals(row.first.width, epsilon: 1));
          }
        }
        await roomUnmount(tester);
      });
    }
  }

  for (final mode in ['3 Đồng Xu', 'Mai Hoa', 'Cỏ Thi']) {
    testWidgets('trợ năng: phòng gieo ($mode) đạt chuẩn vùng chạm và nhãn', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await roomPump(tester);
      await tester.tap(find.text(mode));
      await tester.pump();
      await expectAccessible(tester);
      handle.dispose();
      await roomUnmount(tester);
    });
  }

  testWidgets('trợ năng: hào vừa ghi được thông báo bằng vùng đọc trực tiếp', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await roomPump(tester, faces: [true, true, true]); // 9: dương, hào động
    expect(find.bySemanticsLabel('Đã lập 0/6 hào.'), findsOneWidget);
    await roomToss(tester);
    final node = tester.getSemantics(
      find.bySemanticsLabel('Đã lập 1/6 hào. Hào 1: dương, hào động'),
    );
    expect(node.flagsCollection.isLiveRegion, isTrue);
    handle.dispose();
    await roomUnmount(tester);
  });
}
