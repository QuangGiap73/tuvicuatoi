import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_coin_toss.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/cast/kd_coin_face.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/cast/kd_coin_marks.dart';

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

Iterable<KdCoinSide> _sides(WidgetTester tester) => [
  for (final e in tester.widgetList<KdCoinFace>(
    find.byType(KdCoinFace, skipOffstage: false),
  ))
    e.side,
];

void main() {
  test('Dương là mặt lưng (3 điểm), Âm là mặt Càn Long (2 điểm)', () {
    expect(KdCoinSide.of(KdCoin.yang), KdCoinSide.back);
    expect(KdCoinSide.of(KdCoin.yin), KdCoinSide.front);
    expect(KdCoin.yang.faceName, 'Mặt lưng');
    expect(KdCoin.yin.faceName, 'Càn Long');
    expect(KdCoin.yang.value, 3);
    expect(KdCoin.yin.value, 2);
    // Chưa tung: mặt chữ trung tính, không giả kết quả.
    expect(KdCoinSide.of(null), KdCoinSide.front);
    expect(KdCoinSide.back.opposite, KdCoinSide.front);
    expect(KdCoinSide.front.opposite, KdCoinSide.back);
  });

  for (final c in [KdCoin.yang, KdCoin.yin]) {
    testWidgets('đồng xu ${c.label}: dừng lại đúng mặt kết quả', (
      tester,
    ) async {
      final anim = AnimationController(
        vsync: tester,
        duration: const Duration(seconds: 1),
      );
      addTearDown(anim.dispose);
      await tester.pumpWidget(
        _host(KdCoinFlip(animation: anim, index: 0, result: c, diameter: 80)),
      );
      // Đứng yên: chỉ một mặt trong cây là mặt kết quả.
      expect(_sides(tester), [KdCoinSide.of(c)]);

      // Đang xoay: cả hai mặt đều có trong cây (một mặt ẩn), mặt kia là mặt đối.
      anim.value = .4;
      await tester.pump();
      expect(_sides(tester).toSet(), {
        KdCoinSide.of(c),
        KdCoinSide.of(c).opposite,
      });

      // Xoay xong: lại chỉ còn mặt kết quả.
      anim.value = 1;
      await tester.pump();
      expect(_sides(tester), [KdCoinSide.of(c)]);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('vẽ được cả hai mặt ở mọi cỡ, kể cả rất nhỏ', (tester) async {
    for (final d in [24.0, 40.0, 84.0]) {
      await tester.pumpWidget(
        _host(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              KdCoinFace(side: KdCoinSide.back, diameter: d),
              KdCoinFace(side: KdCoinSide.front, diameter: d),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(KdCoinFace).first), Size.square(d));
    }
  });

  test('chữ Mãn nằm gọn giữa khung lỗ và đường chỉ của vành', () {
    const r = 100.0;
    // Khung lỗ rộng 0.64r (mỗi bên 0.32r), đường chỉ vành ở 0.86r.
    final left = kdManchuLeft(const Offset(-.6 * r, 0), r).getBounds();
    final right = kdManchuRight(const Offset(.582 * r, 0), r).getBounds();
    for (final b in [left, right]) {
      expect(b.height, greaterThan(.55 * r), reason: 'cột chữ cao khoảng 0.6r');
      expect(b.top, greaterThan(-.4 * r));
      expect(b.bottom, lessThan(.4 * r));
    }
    expect(left.right, lessThan(-.36 * r), reason: 'không đè lên khung lỗ');
    expect(left.left, greaterThan(-.82 * r), reason: 'không chạm vành');
    expect(right.left, greaterThan(.36 * r));
    expect(right.right, lessThan(.82 * r));
    // Hai cột là hai chữ khác nhau, không phải một nét lật đối xứng.
    expect(left.width, isNot(closeTo(right.width, .01 * r)));
  });

  testWidgets('lỗ vuông giữa đồng thủng thật, thân đồng thì đặc', (
    tester,
  ) async {
    for (final side in KdCoinSide.values) {
      final key = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: RepaintBoundary(
              key: key,
              child: KdCoinFace(side: side, diameter: 100),
            ),
          ),
        ),
      );
      late ByteData pixels;
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        pixels = (await image.toByteData())!;
      });
      int alphaAt(int x, int y) => pixels.getUint8((y * 100 + x) * 4 + 3);
      expect(alphaAt(50, 50), lessThan(8), reason: '${side.name}: giữa lỗ');
      expect(alphaAt(50, 28), 255, reason: '${side.name}: thân đồng trên lỗ');
      expect(alphaAt(28, 50), 255, reason: '${side.name}: thân đồng cạnh lỗ');
    }
  });
}
