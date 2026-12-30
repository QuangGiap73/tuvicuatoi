import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/ai_chat/presentation/state/ai_chat_launcher_suppression.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_error.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_cast_provider.dart';
import 'kd_cast_room_harness.dart';

void main() {
  testWidgets('phòng gieo: câu hỏi, 3 cách gieo, đồng xu, bảng 6 hào', (
    tester,
  ) async {
    await roomPump(tester);
    expect(find.text('Phòng Gieo Quẻ'), findsOneWidget);
    expect(find.text('NIỆM SỰ CẦN HỎI'), findsOneWidget);
    expect(find.text('0/500'), findsOneWidget);
    expect(find.textContaining('Giờ '), findsOneWidget);
    for (final m in ['3 Đồng Xu', 'Mai Hoa', 'Cỏ Thi']) {
      expect(find.text(m), findsOneWidget);
    }
    expect(find.text('Tung 3 đồng xu · Hào 1'), findsOneWidget);
    expect(find.text('Đã lập 0/6 hào'), findsOneWidget);
    expect(find.text('Gieo nhanh 6 hào'), findsOneWidget);
    for (var i = 1; i <= 6; i++) {
      expect(find.text('H$i'), findsOneWidget);
    }
    // Chưa tung thì chưa có kết quả nào hiện ra.
    expect(find.text('Dương · 3đ'), findsNothing);
    expect(find.text('Âm · 2đ'), findsNothing);
    await roomUnmount(tester);
  });

  testWidgets('tung một lần: xoay rồi ghi hào 1, hiện mặt đồng xu', (
    tester,
  ) async {
    await roomPump(tester);
    await tester.tap(find.text('Tung 3 đồng xu · Hào 1'));
    await tester.pump();
    expect(find.text('Đồng xu đang xoay…'), findsOneWidget);
    expect(find.text('Đã lập 0/6 hào'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.text('Đã lập 1/6 hào'), findsOneWidget);
    expect(find.text('Tung 3 đồng xu · Hào 2'), findsOneWidget);
    // Kịch bản Dương, Âm, Âm.
    expect(find.text('Dương · 3đ'), findsOneWidget);
    expect(find.text('Âm · 2đ'), findsNWidgets(2));
    // Dương là mặt lưng, Âm là mặt Càn Long.
    expect(find.text('Mặt lưng'), findsOneWidget);
    expect(find.text('Càn Long'), findsNWidgets(2));
    expect(roomContainer.read(kdCastProvider).lines, [7]);
    await roomUnmount(tester);
  });

  testWidgets('bấm liên tục lúc đồng xu đang xoay chỉ ghi một hào', (
    tester,
  ) async {
    await roomPump(tester);
    await tester.tap(find.text('Tung 3 đồng xu · Hào 1'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Đồng xu đang xoay…'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 1200));
    expect(roomContainer.read(kdCastProvider).lines, hasLength(1));
    await roomUnmount(tester);
  });

  testWidgets('chế độ giảm chuyển động: ghi hào ngay, không xoay', (
    tester,
  ) async {
    await roomPump(tester, reduceMotion: true);
    await tester.tap(find.text('Tung 3 đồng xu · Hào 1'));
    await tester.pump();
    expect(find.text('Đã lập 1/6 hào'), findsOneWidget);
    expect(find.text('Đồng xu đang xoay…'), findsNothing);
    await roomUnmount(tester);
  });

  testWidgets('tung đủ 6 lần rồi lập quẻ: mở lá quẻ thật, rồi gieo mới', (
    tester,
  ) async {
    await roomPump(tester);
    await tester.enterText(find.byType(TextField), 'Có nên nhận việc mới?');
    for (var i = 0; i < 6; i++) {
      await roomToss(tester);
    }
    expect(find.text('Đã lập 6/6 hào'), findsOneWidget);
    expect(find.text('Lập Lá Quẻ'), findsOneWidget);
    expect(find.text('Gieo lại từ đầu'), findsOneWidget);
    expect(find.text('Gieo nhanh 6 hào'), findsNothing);

    await tester.tap(find.text('Lập Lá Quẻ'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(roomRepo.castRequests.single.lines, List.filled(6, 7));
    expect(find.text('Lá Quẻ & Luận Giải'), findsOneWidget);
    expect(find.text('Hỏa Thiên\nĐại Hữu'), findsOneWidget);
    expect(find.text('Hỏa Trạch\nKhuê'), findsOneWidget);
    expect(find.textContaining('CHỦ #'), findsOneWidget);
    expect(find.textContaining('BIẾN #'), findsOneWidget);
    expect(find.text('“Có nên nhận việc mới?”'), findsOneWidget);
    expect(find.textContaining('Không Vong: Thân - Dậu'), findsOneWidget);

    await tester.ensureVisible(find.text('Gieo Quẻ Mới'));
    await tester.tap(find.text('Gieo Quẻ Mới'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Phòng Gieo Quẻ'), findsOneWidget);
    expect(find.text('Đã lập 0/6 hào'), findsOneWidget);
    expect(find.text('0/500'), findsOneWidget, reason: 'câu hỏi cũ đã xóa');
    await roomUnmount(tester);
  });

  testWidgets('gieo nhanh rồi gieo lại từ đầu', (tester) async {
    await roomPump(tester);
    await tester.tap(find.text('Gieo nhanh 6 hào'));
    await tester.pump();
    expect(find.text('Đã lập 6/6 hào'), findsOneWidget);
    await tester.tap(find.text('Gieo lại từ đầu'));
    await tester.pump();
    expect(find.text('Đã lập 0/6 hào'), findsOneWidget);
    expect(find.text('Tung 3 đồng xu · Hào 1'), findsOneWidget);
    await roomUnmount(tester);
  });

  testWidgets('lỗi mạng khi lập quẻ: báo lỗi, giữ 6 hào, bấm thử lại', (
    tester,
  ) async {
    await roomPump(tester);
    roomRepo.castError = KdException.of(KdErrorKind.offline);
    await tester.tap(find.text('Gieo nhanh 6 hào'));
    await tester.pump();
    await tester.tap(find.text('Lập Lá Quẻ'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
    expect(find.text('Thử lập lại'), findsOneWidget);
    expect(find.text('Đã lập 6/6 hào'), findsOneWidget);
    expect(find.text('Lá Quẻ & Luận Giải'), findsNothing);

    roomRepo.castError = null;
    await tester.tap(find.text('Thử lập lại'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Lá Quẻ & Luận Giải'), findsOneWidget);
    await roomUnmount(tester);
  });

  testWidgets('đổi tab rồi quay lại vẫn giữ câu hỏi và các hào đã gieo', (
    tester,
  ) async {
    await roomPump(tester);
    await tester.enterText(find.byType(TextField), 'Việc nhà');
    await roomToss(tester);
    await tester.tap(find.text('64 Quẻ'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pump();
    expect(find.text('Việc nhà'), findsOneWidget);
    expect(find.text('Đã lập 1/6 hào'), findsOneWidget);
    await roomUnmount(tester);
  });

  testWidgets('nút AI nổi bị ẩn ở phòng gieo, hiện lại ở tab khác', (
    tester,
  ) async {
    await roomPump(tester);
    await tester.pump();
    expect(roomContainer.read(aiChatLauncherSuppressionProvider), 1);
    await tester.tap(find.text('64 Quẻ'));
    await tester.pump();
    await tester.pump();
    expect(roomContainer.read(aiChatLauncherSuppressionProvider), 0);
    await roomUnmount(tester);
  });

  testWidgets('bảng 6 hào đọc được bằng trình đọc màn hình', (tester) async {
    final handle = tester.ensureSemantics();
    await roomPump(tester, faces: [true, true, true]); // 9: dương, hào động
    await roomToss(tester);
    expect(find.bySemanticsLabel('Hào 1: dương, hào động'), findsOneWidget);
    expect(find.bySemanticsLabel('Hào 2: chưa gieo'), findsOneWidget);
    handle.dispose();
    await roomUnmount(tester);
  });
}
