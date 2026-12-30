import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_coin_toss.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/cast/kd_coin_face.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/cast/kd_coin_flight.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/cast/kd_coin_marks.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/cast/kd_coin_pose.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/cast/kd_coin_sprites.dart';

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

/// Các mặt vector đang có trong cây (đồng xu nằm yên).
Iterable<KdCoinSide> _sides(WidgetTester tester) => [
  for (final e in tester.widgetList<KdCoinFace>(
    find.byType(KdCoinFace, skipOffstage: false),
  ))
    e.side,
];

/// Lớp vẽ đồng xu đang bay (ảnh dựng sẵn).
List<KdCoinFlightPainter> _flights(WidgetTester tester) => [
  for (final p in tester.widgetList<CustomPaint>(find.byType(CustomPaint)))
    if (p.painter is KdCoinFlightPainter) p.painter! as KdCoinFlightPainter,
];

/// Độ trong suốt (0–255) tại điểm ảnh (x, y) của ảnh vuông [side] điểm ảnh.
int _alphaAt(ByteData pixels, int side, int x, int y) =>
    pixels.getUint8((y * side + x) * 4 + 3);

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

  group('tư thế bay của đồng xu', () {
    test('bắt đầu và kết thúc đều nằm yên, mặt kết quả hướng lên', () {
      for (var i = 0; i < 3; i++) {
        final start = KdCoinPose.at(0, index: i, diameter: 80);
        final end = KdCoinPose.at(1, index: i, diameter: 80);
        expect(start.lift, 0);
        expect(start.showsResult, isTrue);
        expect(end.lift, closeTo(0, 1e-9));
        expect(end.showsResult, isTrue);
        // Số nguyên vòng quay, mỗi đồng nhiều hơn đồng trước một vòng.
        expect(end.angle, closeTo(2 * math.pi * (3 + i), 1e-9));
      }
    });

    test('đang bay thì nảy lên và có lúc lộ mặt đối diện', () {
      var sawOpposite = false;
      var highest = 0.0;
      for (var step = 1; step < 100; step++) {
        final pose = KdCoinPose.at(step / 100, index: 0, diameter: 80);
        if (!pose.showsResult) sawOpposite = true;
        highest = math.max(highest, pose.lift);
      }
      expect(sawOpposite, isTrue);
      expect(highest, closeTo(80 * KdCoinPose.liftRatio, 3));
    });

    test('ba đồng xu xuất phát lệch nhịp nhau', () {
      const t = KdCoinPose.stagger * .8;
      expect(KdCoinPose.at(t, index: 0, diameter: 80).angle, greaterThan(0));
      expect(KdCoinPose.at(t, index: 1, diameter: 80).angle, 0);
      expect(KdCoinPose.at(t, index: 2, diameter: 80).lift, 0);
    });
  });

  for (final c in [KdCoin.yang, KdCoin.yin]) {
    testWidgets('đồng xu ${c.label}: nằm yên, bay, rồi rơi đúng mặt kết quả', (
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
      // Nằm yên: vẽ nét vector của mặt kết quả, không có lớp bay.
      expect(_sides(tester), [KdCoinSide.of(c)]);
      expect(_flights(tester), isEmpty);

      // Đang bay: chuyển sang lớp vẽ ảnh dựng sẵn, mặt rơi xuống là mặt kết quả.
      anim.value = .4;
      await tester.pump();
      expect(_sides(tester), isEmpty);
      expect(_flights(tester).single.faceUp, KdCoinSide.of(c));

      // Rơi xong: lại là mặt vector của kết quả.
      anim.value = 1;
      await tester.pump();
      expect(_sides(tester), [KdCoinSide.of(c)]);
      expect(_flights(tester), isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('bay đủ mọi khung hình mà không lỗi, kể cả khi không có ảnh dựng '
      'sẵn', (tester) async {
    for (final unsupported in [false, true]) {
      KdCoinSprites.reset(unsupported: unsupported);
      final anim = AnimationController(
        vsync: tester,
        duration: const Duration(seconds: 1),
      );
      addTearDown(anim.dispose);
      await tester.pumpWidget(
        _host(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                KdCoinFlip(
                  animation: anim,
                  index: i,
                  result: i.isEven ? KdCoin.yang : KdCoin.yin,
                  diameter: 70,
                ),
            ],
          ),
        ),
      );
      for (var step = 0; step <= 20; step++) {
        anim.value = step / 20;
        await tester.pump();
      }
      expect(
        tester.takeException(),
        isNull,
        reason: 'unsupported=$unsupported',
      );
    }
    KdCoinSprites.reset();
  });

  group('ảnh dựng sẵn của đồng xu', () {
    setUp(KdCoinSprites.reset);
    tearDown(KdCoinSprites.reset);

    testWidgets('mỗi mặt một ảnh, đúng cỡ điểm ảnh, dùng chung giữa ba đồng', (
      tester,
    ) async {
      expect(KdCoinSprites.isReady(80, 2), isFalse);
      final back = KdCoinSprites.of(KdCoinSide.back, 80, 2);
      final front = KdCoinSprites.of(KdCoinSide.front, 80, 2);
      expect(back, isNotNull, reason: 'máy chạy test dựng được ảnh');
      expect(front, isNotNull);
      expect([back!.width, back.height], [160, 160]);
      expect(identical(back, front), isFalse);
      // Lần sau lấy lại đúng ảnh cũ, không dựng lại.
      expect(identical(KdCoinSprites.of(KdCoinSide.back, 80, 2), back), isTrue);
      expect(KdCoinSprites.isReady(80, 2), isTrue);
      // Cỡ khác thì ảnh khác.
      expect(KdCoinSprites.of(KdCoinSide.back, 80, 3)!.width, 240);
    });

    testWidgets('lỗ vuông vẫn thủng thật trong ảnh, thân đồng thì đặc', (
      tester,
    ) async {
      for (final side in KdCoinSide.values) {
        final image = KdCoinSprites.of(side, 100, 1)!;
        late ByteData pixels;
        await tester.runAsync(() async => pixels = (await image.toByteData())!);
        expect(_alphaAt(pixels, 100, 50, 50), lessThan(8), reason: '$side lỗ');
        expect(_alphaAt(pixels, 100, 50, 28), 255, reason: '$side thân trên');
        expect(_alphaAt(pixels, 100, 28, 50), 255, reason: '$side thân trái');
      }
    });

    testWidgets('lớp bay vẽ đúng chỗ: đang nằm yên thì trùng nét vector', (
      tester,
    ) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: RepaintBoundary(
              key: key,
              child: CustomPaint(
                size: const Size.square(100),
                painter: KdCoinFlightPainter(
                  animation: const AlwaysStoppedAnimation(0),
                  index: 0,
                  faceUp: KdCoinSide.front,
                  diameter: 100,
                  ratio: 1,
                ),
              ),
            ),
          ),
        ),
      );
      late ByteData pixels;
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        pixels = (await (await boundary.toImage()).toByteData())!;
      });
      expect(_alphaAt(pixels, 100, 50, 50), lessThan(8), reason: 'giữa lỗ');
      expect(_alphaAt(pixels, 100, 50, 28), 255, reason: 'thân đồng trên lỗ');
      expect(_alphaAt(pixels, 100, 28, 50), 255, reason: 'thân đồng cạnh lỗ');
    });
  });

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
