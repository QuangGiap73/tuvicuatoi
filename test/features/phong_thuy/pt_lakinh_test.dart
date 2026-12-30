import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/phong_thuy/data/phong_thuy_repository.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_compass.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_format.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/painters/pt_dial_geometry.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_analysis_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_hub_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/widgets/pt_compass_dial.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/widgets/pt_part_lakinh.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/widgets/pt_reading_notes.dart';
import 'package:tuvicuatoi/features/phong_thuy/state/pt_hub_state.dart';

import 'pt_fake_repository.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 1400),
  double scale = 1,
  VoidCallback? onNext,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      phongThuyRepositoryProvider.overrideWithValue(FakePtRepository()),
      ptAnalyzeDebounceProvider.overrideWithValue(Duration.zero),
    ],
  );
  // Gỡ cây widget trước để hủy bộ hẹn giờ gọi phân tích.
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    container.dispose();
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MediaQuery(
        data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: PtPartLakinh(onNext: onNext ?? () {}),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return container;
}

double _deg(ProviderContainer c) => c.read(ptMeasureProvider).facingDeg;

void main() {
  group('Định dạng và đọc độ', () {
    test('ptFormatDeg: dấu phẩy, bỏ ",0"', () {
      expect(ptFormatDeg(134.5), '134,5');
      expect(ptFormatDeg(180), '180');
      expect(ptFormatDeg(0), '0');
      expect(ptFormatDeg(359.94), '359,9');
    });

    test('ptParseDeg: nhận phẩy và chấm, đưa về vòng tròn, loại chữ', () {
      expect(ptParseDeg('134,5'), 134.5);
      expect(ptParseDeg(' 90.25 '), 90.25);
      expect(ptParseDeg('360'), 0);
      expect(ptParseDeg('-30'), 330);
      expect(ptParseDeg('abc'), isNull);
      expect(ptParseDeg(''), isNull);
    });

    test('hướng chính gần nhất', () {
      expect(ptNearestDirectionIndex(0), 0);
      expect(ptNearestDirectionIndex(359), 0);
      expect(ptNearestDirectionIndex(22.4), 0);
      expect(ptNearestDirectionIndex(22.6), 1);
      expect(ptNearestDirectionIndex(134.5), 3);
      expect(ptNearestDirectionIndex(180), 4);
    });
  });

  group('Hình học mặt la bàn', () {
    test('Bắc trên: 0° ở đỉnh, 90° ở bên phải', () {
      const g = PtDialGeometry(400, northTop: true);
      final top = g.point(0, 100);
      expect(top.dx, closeTo(200, 1e-9));
      expect(top.dy, closeTo(100, 1e-9));
      final right = g.point(90, 100);
      expect(right.dx, closeTo(300, 1e-9));
      expect(right.dy, closeTo(200, 1e-9));
    });

    test('Nam trên: 180° ở đỉnh', () {
      const g = PtDialGeometry(400, northTop: false);
      final top = g.point(180, 100);
      expect(top.dx, closeTo(200, 1e-9));
      expect(top.dy, closeTo(100, 1e-9));
    });

    test('degreeAt là ngược của point ở mọi độ và cả hai chiều', () {
      for (final north in [true, false]) {
        final g = PtDialGeometry(360, northTop: north);
        for (var d = 0.0; d < 360; d += 7.5) {
          expect(g.degreeAt(g.point(d, 80)), closeTo(d, 1e-6), reason: '$d');
        }
      }
    });
  });

  group('Cảnh báo sát ranh', () {
    test('giữa Sơn: không cảnh báo', () {
      expect(
        PtReadingNotes.warning(PtCompassReading.at(180), PtViewMode.friendly),
        isNull,
      );
    });

    test('sát ranh: lời Phổ thông và Chuyên sâu khác nhau', () {
      final r = PtCompassReading.at(187.5);
      expect(r.khongVong, isNotNull);
      final friendly = PtReadingNotes.warning(r, PtViewMode.friendly)!;
      expect(friendly.$1, 'Góc đo nằm sát ranh giới giữa hai hướng');
      expect(friendly.$2, contains('187,5°'));
      final researcher = PtReadingNotes.warning(r, PtViewMode.researcher)!;
      expect(researcher.$1, startsWith('Cảnh báo'));
    });

    test('Kiêm hướng: nêu Sơn bên cạnh', () {
      final r = PtCompassReading.at(185);
      expect(r.lineStatus, PtLineStatus.kiemHuong);
      final w = PtReadingNotes.warning(r, PtViewMode.researcher)!;
      expect(w.$1, contains('kiêm'));
      expect(w.$1, contains(r.kiemMountain!.name));
    });
  });

  group('Phần La Kinh', () {
    testWidgets('mở ở 180° Nam, có la bàn, thanh độ và 8 chip', (tester) async {
      final c = await _pump(tester);
      expect(_deg(c), 180);
      expect(find.byType(PtCompassDial), findsOneWidget);
      // 8 chip viết tắt trên một hàng, nhãn đọc màn hình là tên đầy đủ.
      for (final short in ptDirectionShort) {
        expect(find.text(short), findsOneWidget);
      }
      expect(find.text('Xem Bản Đồ 9 Góc Nhà →'), findsOneWidget);
    });

    testWidgets('chạm đỉnh la bàn đặt 0°, chạm bên phải đặt 90°', (
      tester,
    ) async {
      final c = await _pump(tester);
      final rect = tester.getRect(find.byType(PtCompassDial));
      final center = rect.center;
      final r = rect.width * 0.3;
      await tester.tapAt(center + Offset(0, -r));
      expect(_deg(c), closeTo(0, 0.1));
      await tester.tapAt(center + Offset(r, 0));
      expect(_deg(c), closeTo(90, 0.1));
    });

    testWidgets('kéo quanh tâm đổi số đo; Nam trên đảo chiều', (tester) async {
      final c = await _pump(tester);
      final center = tester.getRect(find.byType(PtCompassDial)).center;
      final r = tester.getRect(find.byType(PtCompassDial)).width * 0.3;
      final gesture = await tester.startGesture(center + Offset(0, r));
      await gesture.moveTo(center + Offset(-r, 0));
      await gesture.up();
      expect(_deg(c), closeTo(270, 0.1));

      c
          .read(ptViewSettingsProvider.notifier)
          .setOrientation(PtOrientation.southTop);
      await tester.pump();
      await tester.tapAt(center + Offset(0, -r));
      expect(_deg(c), closeTo(180, 0.1), reason: 'Nam trên: đỉnh là 180°');
    });

    testWidgets('chip hướng đặt đúng độ và đánh dấu đã chọn', (tester) async {
      final c = await _pump(tester);
      await tester.tap(find.text('TB'));
      await tester.pump();
      expect(_deg(c), 315);
      expect(find.text('Mặt tiền Tây Bắc'), findsOneWidget);
      expect(find.text('315°'), findsOneWidget);
    });

    testWidgets('ô nhập độ: áp dụng khi bấm Xong, số sai thì trả lại', (
      tester,
    ) async {
      final c = await _pump(tester);
      await tester.enterText(find.byType(TextField).first, '134,5');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(_deg(c), 134.5);
      expect(find.text('Mặt tiền Đông Nam'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, '');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(_deg(c), 134.5, reason: 'ô trống giữ số cũ');
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        '134,5',
      );
    });

    testWidgets('kéo la bàn cập nhật chữ trong ô nhập khi không đang gõ', (
      tester,
    ) async {
      final c = await _pump(tester);
      c.read(ptMeasureProvider.notifier).setFacing(45);
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        '45',
      );
    });

    testWidgets('setFacing làm tròn 0,1° và đưa về 0–360', (tester) async {
      final c = await _pump(tester);
      final m = c.read(ptMeasureProvider.notifier);
      m.setFacing(365.04);
      expect(_deg(c), 5);
      m.setFacing(-0.04);
      expect(_deg(c), 0);
      m.setFacing(359.97);
      expect(_deg(c), 0, reason: 'làm tròn lên thành 360 = 0');
    });

    testWidgets('sát ranh hiện hộp cảnh báo, giữa Sơn thì không', (
      tester,
    ) async {
      final c = await _pump(tester);
      expect(find.textContaining('sát ranh'), findsNothing);
      c.read(ptMeasureProvider.notifier).setFacing(187.5);
      await tester.pump();
      expect(
        find.text('Góc đo nằm sát ranh giới giữa hai hướng'),
        findsOneWidget,
      );
    });

    testWidgets(
      'Chuyên sâu: tọa/hướng ở tâm, chip kèm Sơn, chú giải thước đồng',
      (tester) async {
        final c = await _pump(tester);
        c.read(ptViewSettingsProvider.notifier).setMode(PtViewMode.researcher);
        c.read(ptMeasureProvider.notifier).setFacing(134.5);
        await tester.pump();
        expect(find.text('Tọa Càn · Hướng Tốn'), findsOneWidget);
        expect(find.text('Tốn 135°'), findsOneWidget);
        expect(find.text('Thước đồng 360°'), findsOneWidget);
        expect(find.text('Tọa hậu (Càn)'), findsOneWidget);
      },
    );

    testWidgets('trợ năng: la bàn tăng/giảm từng độ', (tester) async {
      final handle = tester.ensureSemantics();
      final c = await _pump(tester);
      final node = find.semantics.byLabel('La Kinh 24 Sơn');
      expect(node, findsOneWidget);
      tester.semantics.increase(node);
      await tester.pump();
      expect(_deg(c), 181);
      tester.semantics.decrease(node);
      await tester.pump();
      tester.semantics.decrease(node);
      await tester.pump();
      expect(_deg(c), 179);
      handle.dispose();
    });

    testWidgets('nút sang phần kế gọi onNext', (tester) async {
      var next = 0;
      await _pump(tester, onNext: () => next++);
      await tester.ensureVisible(find.text('Xem Bản Đồ 9 Góc Nhà →'));
      await tester.tap(find.text('Xem Bản Đồ 9 Góc Nhà →'));
      expect(next, 1);
    });

    for (final width in [288.0, 360.0, 412.0]) {
      for (final scale in [1.0, 1.6]) {
        testWidgets('không tràn ở ${width.toInt()}px, chữ $scale×', (
          tester,
        ) async {
          final c = await _pump(tester, size: Size(width, 1600), scale: scale);
          expect(tester.takeException(), isNull);
          c.read(ptMeasureProvider.notifier).setFacing(187.5);
          c
              .read(ptViewSettingsProvider.notifier)
              .setMode(PtViewMode.researcher);
          await tester.pump();
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('chip viết tắt nằm cùng một hàng', (tester) async {
      await _pump(tester);
      expect(
        tester.getTopLeft(find.text('B')).dy,
        tester.getTopLeft(find.text('TB')).dy,
      );
    });

    testWidgets('chữ lớn: chip xếp 4 × 2', (tester) async {
      await _pump(tester, scale: 1.6, size: const Size(390, 2400));
      expect(
        tester.getTopLeft(find.text('N')).dy,
        greaterThan(tester.getTopLeft(find.text('B')).dy),
      );
    });

    testWidgets('nút − / + đổi 1° và vòng qua 0°', (tester) async {
      final c = await _pump(tester);
      c.read(ptMeasureProvider.notifier).setFacing(0);
      await tester.pump();
      await tester.tap(find.byIcon(Icons.remove_rounded).first);
      await tester.pump();
      expect(_deg(c), 359);
      await tester.tap(find.byIcon(Icons.add_rounded).first);
      await tester.pump();
      expect(_deg(c), 0);
    });
  });
}
