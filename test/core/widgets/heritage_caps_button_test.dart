import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/core/widgets/heritage/heritage_caps_button.dart';

void main() {
  Future<double> widthOf(
    WidgetTester tester, {
    double? padding,
    HeritageTone tone = HeritageTone.gold,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: HeritageCapsButton(
              label: 'Vận Hạn Năm',
              size: HeritageCapsSize.pill,
              tone: tone,
              horizontalPadding: padding,
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
    return tester.getSize(find.byType(HeritageCapsButton)).width;
  }

  testWidgets('lề ghi đè quá nhỏ được nâng lên vừa chừa hoa văn đầu nút', (
    tester,
  ) async {
    await tester.runAsync(HeritageArt.preload);

    final tiny = await widthOf(tester, padding: 2);
    final small = await widthOf(tester, padding: 10);
    final roomy = await widthOf(tester, padding: 40);

    expect(tiny, small, reason: 'cả hai đều bị nâng lên mức tối thiểu');
    expect(roomy, greaterThan(small), reason: 'lề lớn hơn vẫn được tôn trọng');
  });

  testWidgets('đầu đỏ son rộng hơn đầu vàng nên chừa nhiều lề hơn', (
    tester,
  ) async {
    await tester.runAsync(HeritageArt.preload);

    final gold = await widthOf(tester, padding: 2);
    final crimson = await widthOf(
      tester,
      padding: 2,
      tone: HeritageTone.crimson,
    );

    expect(crimson, greaterThan(gold));
  });
}
