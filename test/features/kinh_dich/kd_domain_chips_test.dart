import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_interpretation.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/result/kd_domain_chips.dart';

Future<List<KdDomain>> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 700),
  double textScale = 1,
}) async {
  final picked = <KdDomain>[];
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: KdDomainChips(selected: KdDomain.auto, onSelect: picked.add),
          ),
        ),
      ),
    ),
  );
  return picked;
}

void main() {
  testWidgets('đủ 8 lĩnh vực, xếp lưới hai cột đều nhau', (tester) async {
    await _pump(tester);
    for (final d in ['Tự nhận diện', 'Công danh', 'Tài lộc', 'Tình duyên']) {
      expect(find.text(d), findsOneWidget);
    }
    // Hai ô cùng hàng có cùng độ rộng và cùng cao.
    final a = tester.getSize(
      find
          .ancestor(of: find.text('Tài lộc'), matching: find.byType(Container))
          .first,
    );
    final b = tester.getSize(
      find
          .ancestor(
            of: find.text('Tình duyên'),
            matching: find.byType(Container),
          )
          .first,
    );
    expect(a.width, b.width);
    expect(a.height, b.height);
    expect(
      tester.getTopLeft(find.text('Tình duyên')).dy,
      tester.getTopLeft(find.text('Tài lộc')).dy,
    );
  });

  testWidgets('chạm một ô gọi onSelect đúng lĩnh vực', (tester) async {
    final picked = await _pump(tester);
    await tester.tap(find.text('Sức khỏe'));
    await tester.tap(find.text('Công danh'));
    expect(picked, [KdDomain.sucKhoe, KdDomain.congDanh]);
  });

  testWidgets('đọc màn hình vẫn nghe tên đầy đủ "Công danh & Sự nghiệp"', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    expect(find.bySemanticsLabel('Công danh & Sự nghiệp'), findsOneWidget);
    handle.dispose();
  });

  for (final c in [(320.0, 1.0), (390.0, 1.6), (288.0, 1.6)]) {
    testWidgets(
      'màn hẹp / chữ lớn (${c.$1.toInt()}px, ${c.$2}×): một cột, không tràn',
      (tester) async {
        await _pump(tester, size: Size(c.$1, 900), textScale: c.$2);
        expect(tester.takeException(), isNull);
        expect(
          tester.getTopLeft(find.text('Tình duyên')).dy,
          greaterThan(tester.getTopLeft(find.text('Tài lộc')).dy),
        );
      },
    );
  }
}
