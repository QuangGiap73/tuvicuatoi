import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/result/kd_chuhy_view.dart';

import 'kd_fixtures.dart';

Future<void> _pump(WidgetTester tester, Size size, double scale) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: KdChuHyView(
              cast: KdCast.fromBody(kdFixture('cast_one_moving')),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  for (final c in [(288.0, 1.3), (320.0, 1.0), (390.0, 1.0)]) {
    testWidgets(
      'nhãn ĐỌC CHÍNH ngang hàng với dòng đầu của tiêu đề (${c.$1.toInt()}px, ${c.$2}×)',
      (tester) async {
        await _pump(tester, Size(c.$1, 900), c.$2);
        final badge = find.text('ĐỌC CHÍNH').first;
        final title = find.textContaining('HÀO TỪ').first;
        final b = tester.getRect(badge);
        final t = tester.getRect(title);
        // Dòng đầu của tiêu đề: từ mép trên tới nửa dòng đầu.
        final firstLineHeight = t.height > 22
            ? t.height / (t.height > 40 ? 2 : 1)
            : t.height;
        expect(
          b.center.dy,
          lessThanOrEqualTo(t.top + firstLineHeight + 2),
          reason: 'nhãn không được trôi xuống giữa tiêu đề nhiều dòng',
        );
        expect(b.top, greaterThanOrEqualTo(t.top - 6));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'nhãn THAM KHẢO ngang hàng với dòng đầu của tiêu đề (${c.$1.toInt()}px, ${c.$2}×)',
      (tester) async {
        await _pump(tester, Size(c.$1, 900), c.$2);
        final badge = find.text('THAM KHẢO').first;
        final title = find.textContaining('QUÁI TỪ').first;
        final b = tester.getRect(badge);
        final t = tester.getRect(title);
        final lines = t.height > 40 ? 2 : 1;
        final firstLineHeight = t.height / lines;
        expect(
          b.center.dy,
          lessThanOrEqualTo(t.top + firstLineHeight + 2),
          reason: 'nhãn không được trôi xuống giữa tiêu đề nhiều dòng',
        );
        expect(b.top, greaterThanOrEqualTo(t.top - 6));
        // Hai nhãn nằm sát mép phải thẻ như nhau.
        final primary = tester.getRect(find.text('ĐỌC CHÍNH').first);
        expect(b.right, closeTo(primary.right, 0.5));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
