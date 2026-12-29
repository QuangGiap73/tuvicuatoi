import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_question_hints.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_cast_provider.dart';

import 'kd_cast_flow_fakes.dart' show expectAccessible;
import 'kd_cast_room_harness.dart';

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('GỢI Ý CÁCH HỎI'));
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  testWidgets('gợi ý cách hỏi gập sẵn: mở ra thì nút gieo bị đẩy xuống', (
    tester,
  ) async {
    await roomPump(tester, size: const Size(360, 640));
    expect(find.text('GỢI Ý CÁCH HỎI'), findsOneWidget);
    expect(find.text('CÂU HỎI MẪU · CHẠM ĐỂ ĐIỀN'), findsNothing);
    final collapsed = tester.getTopLeft(find.text('Tung 3 đồng xu · Hào 1')).dy;
    await _open(tester);
    final opened = tester.getTopLeft(find.text('Tung 3 đồng xu · Hào 1')).dy;
    // Gập sẵn để nút gieo không bị đẩy xa; mở ra tốn thêm cả trăm px.
    expect(opened - collapsed, greaterThan(150));
    await roomUnmount(tester);
  });

  testWidgets('mở gợi ý: 3 ý, nên / tránh, câu hỏi mẫu; gập lại được', (
    tester,
  ) async {
    await roomPump(tester);
    await _open(tester);
    for (final step in KdQuestionGuide.steps) {
      expect(find.text(step), findsOneWidget);
    }
    expect(find.textContaining('Tránh:', findRichText: true), findsOneWidget);
    expect(find.textContaining('Nên:', findRichText: true), findsOneWidget);
    expect(find.text('CÂU HỎI MẪU · CHẠM ĐỂ ĐIỀN'), findsOneWidget);
    for (final q in KdQuestionGuide.samples) {
      expect(find.text(q), findsOneWidget);
    }
    await _open(tester);
    expect(find.text('CÂU HỎI MẪU · CHẠM ĐỂ ĐIỀN'), findsNothing);
    await roomUnmount(tester);
  });

  testWidgets('chạm câu hỏi mẫu: điền vào ô, đếm ký tự, gợi ý tự gập', (
    tester,
  ) async {
    await roomPump(tester);
    await _open(tester);
    const q =
        'Kế hoạch góp vốn mở cửa hàng cuối năm có thu hồi vốn đúng hạn '
        'không?';
    await tester.tap(find.text(q));
    await tester.pump(const Duration(milliseconds: 200));
    expect(roomContainer.read(kdCastProvider).question, q);
    expect(find.text('${q.characters.length}/500'), findsOneWidget);
    // Ô nhập hiện đúng câu vừa chọn.
    expect(
      find.byWidgetPredicate(
        (w) => w is EditableText && w.controller.text == q,
      ),
      findsOneWidget,
    );
    expect(find.text('CÂU HỎI MẪU · CHẠM ĐỂ ĐIỀN'), findsNothing);
    await roomUnmount(tester);
  });

  testWidgets('câu mẫu thay cho câu đang gõ dở', (tester) async {
    await roomPump(tester);
    await tester.enterText(find.byType(TextField), 'nháp dở');
    await tester.pump();
    await _open(tester);
    await tester.tap(find.text(KdQuestionGuide.samples.first));
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      roomContainer.read(kdCastProvider).question,
      KdQuestionGuide.samples.first,
    );
    await roomUnmount(tester);
  });

  for (final c in [(288.0, 1.6), (360.0, 1.0)]) {
    testWidgets(
      'không tràn, đạt chuẩn trợ năng ở ${c.$1.toInt()}px, chữ ${c.$2}×',
      (tester) async {
        await roomPump(tester, size: Size(c.$1, 900), textScale: c.$2);
        await _open(tester);
        expect(tester.takeException(), isNull);
        await expectAccessible(tester);
        await roomUnmount(tester);
      },
    );
  }
}
