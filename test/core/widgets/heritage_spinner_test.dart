import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/widgets/heritage/heritage_spinner.dart';

/// Nấc hiện tại của vòng chờ (đọc từ lớp vẽ, không có API công khai).
int _step(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(HeritageSpinner),
      matching: find.byType(CustomPaint),
    ),
  );
  // ignore: avoid_dynamic_calls
  return (paint.painter! as dynamic).step.value as int;
}

Future<void> _advance(WidgetTester tester, int milliseconds) async {
  // Từng nhịp 80 ms để hẹn giờ chạy đủ số lần như ngoài đời.
  for (var elapsed = 0; elapsed < milliseconds; elapsed += 80) {
    await tester.pump(const Duration(milliseconds: 80));
  }
}

void main() {
  testWidgets('quay từng nấc, 12 nấc là đủ một vòng', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: HeritageSpinner())),
    );
    expect(_step(tester), 0);
    await _advance(tester, 80);
    expect(_step(tester), 1);
    await _advance(tester, 80 * 11);
    expect(_step(tester), 0, reason: '12 nấc: về lại điểm đầu');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('chỉ phát sinh ~12 khung hình mỗi giây, không phải 60', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: HeritageSpinner())),
    );
    var frames = 0;
    tester.binding.addPersistentFrameCallback((_) => frames++);
    // Một giây của màn hình 60 Hz. Khung hình chỉ được dựng khi có gì yêu cầu:
    // vòng chờ không giữ một Ticker nào nên không đòi khung hình ở mọi nhịp.
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(microseconds: 16667));
    }
    expect(frames, inInclusiveRange(10, 14));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('bị màn khác che (TickerMode tắt) thì đứng yên', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: TickerMode(
          enabled: false,
          child: Center(child: HeritageSpinner()),
        ),
      ),
    );
    await _advance(tester, 800);
    expect(_step(tester), 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hệ điều hành bật giảm chuyển động: đứng yên', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Center(child: HeritageSpinner()),
        ),
      ),
    );
    await _advance(tester, 800);
    expect(_step(tester), 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('xuống nền thì dừng, trở lại thì quay tiếp', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: HeritageSpinner())),
    );
    await _advance(tester, 240);
    expect(_step(tester), 3);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await _advance(tester, 800);
    expect(_step(tester), 3, reason: 'xuống nền: không quay, không đánh thức');

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _advance(tester, 160);
    expect(_step(tester), 5);
    await tester.pumpWidget(const SizedBox());
  });
}
