import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/widgets/mystic_back_button.dart';

void main() {
  testWidgets('uses one consistent back icon and invokes its action', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: MysticBackButton(onPressed: () => taps++)),
      ),
    );

    expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
    expect(tester.getSize(find.byType(MysticBackButton)), const Size(38, 38));

    await tester.tap(find.byType(MysticBackButton));
    expect(taps, 1);
  });

  testWidgets('disabled back button remains visible but cannot be tapped', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: MysticBackButton(onPressed: null)),
      ),
    );

    final inkWell = tester.widget<InkWell>(find.byType(InkWell));
    expect(inkWell.onTap, isNull);
  });

  testWidgets('keeps its visual size inside an AppBar leading slot', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(leading: MysticBackButton(onPressed: () {})),
        ),
      ),
    );

    expect(tester.getSize(find.byType(Ink)), const Size(38, 38));
  });
}
