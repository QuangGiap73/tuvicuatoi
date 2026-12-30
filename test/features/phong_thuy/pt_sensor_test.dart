import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/phong_thuy/data/phong_thuy_repository.dart';
import 'package:tuvicuatoi/features/phong_thuy/data/pt_heading_source.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_heading_filter.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_analysis_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_hub_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_sensor_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/widgets/pt_part_lakinh.dart';
import 'package:tuvicuatoi/features/phong_thuy/state/pt_sensor_state.dart';

import 'pt_fake_repository.dart';

/// Nguồn hướng giả: test tự đẩy mẫu vào [controller].
class FakeHeadingSource implements PtHeadingSource {
  FakeHeadingSource({this.hasSensor = true});

  final bool hasSensor;
  StreamController<PtHeadingSample> controller = StreamController.broadcast();
  int watches = 0;

  @override
  Stream<PtHeadingSample>? watch() {
    watches++;
    return hasSensor ? controller.stream : null;
  }

  void emit(double? heading, {double? accuracy}) =>
      controller.add(PtHeadingSample(heading: heading, accuracy: accuracy));
}

class _Clock {
  Duration now = Duration.zero;
  Duration call() => now;
}

(ProviderContainer, FakeHeadingSource, _Clock) _container({
  bool hasSensor = true,
}) {
  final src = FakeHeadingSource(hasSensor: hasSensor);
  final clock = _Clock();
  final c = ProviderContainer(
    overrides: [
      phongThuyRepositoryProvider.overrideWithValue(FakePtRepository()),
      ptAnalyzeDebounceProvider.overrideWithValue(Duration.zero),
      ptHeadingSourceProvider.overrideWithValue(src),
      ptClockProvider.overrideWithValue(clock.call),
    ],
  );
  return (c, src, clock);
}

double _deg(ProviderContainer c) => c.read(ptMeasureProvider).facingDeg;

void main() {
  group('Bộ lọc hướng', () {
    test('ptAngleDiff đi đường ngắn qua 0°', () {
      expect(ptAngleDiff(350, 10), 20);
      expect(ptAngleDiff(10, 350), -20);
      expect(ptAngleDiff(0, 180).abs(), 180);
      expect(ptAngleDiff(90, 90), 0);
    });

    test('làm mượt không nhảy khi qua 0°/360° và bám theo mẫu mới', () {
      final s = PtHeadingSmoother(alpha: 0.5);
      expect(s.add(359), closeTo(359, 1e-6));
      final v = s.add(1);
      // Trung bình tròn của 359° và 1° là 0°, không phải 180°.
      expect(ptAngleDiff(0, v).abs(), lessThan(0.5));
      for (var i = 0; i < 30; i++) {
        s.add(90);
      }
      expect(s.value, closeTo(90, 0.5));
    });

    test('ổn định chỉ khi đủ 1 giây mà dao động ≤ 2°', () {
      final st = PtHeadingStability();
      var ok = false;
      for (var i = 0; i < 20; i++) {
        ok = st.add(
          100 + (i.isEven ? 0.5 : -0.5),
          Duration(milliseconds: i * 40),
        );
      }
      // Mới 0,76 s: chưa đủ.
      expect(ok, isFalse);
      for (var i = 20; i < 40; i++) {
        ok = st.add(
          100 + (i.isEven ? 0.5 : -0.5),
          Duration(milliseconds: i * 40),
        );
      }
      expect(ok, isTrue);
      // Một cú lia mạnh làm mất ổn định.
      ok = st.add(130, const Duration(milliseconds: 1640));
      expect(ok, isFalse);
    });

    test('ổn định đúng cả khi dao động qua 0°', () {
      final st = PtHeadingStability();
      var ok = false;
      for (var i = 0; i < 40; i++) {
        ok = st.add(i.isEven ? 359.5 : 0.5, Duration(milliseconds: i * 40));
      }
      expect(ok, isTrue);
    });
  });

  group('PtSensorController', () {
    testWidgets('máy không có la bàn: báo không dùng được, số đo giữ nguyên', (
      tester,
    ) async {
      final (c, src, _) = _container(hasSensor: false);
      addTearDown(c.dispose);
      c.listen(ptSensorProvider, (_, _) {});
      c.listen(ptMeasureProvider, (_, _) {});
      c.read(ptSensorProvider.notifier).start();
      expect(c.read(ptSensorProvider).status, PtSensorStatus.unavailable);
      expect(src.watches, 1);
      expect(_deg(c), 180);
      await tester.pump();
    });

    testWidgets('mẫu đầu vào live; chỉ cập nhật số đo khi lệch ≥ 1°', (
      tester,
    ) async {
      final (c, src, _) = _container();
      addTearDown(c.dispose);
      c.listen(ptSensorProvider, (_, _) {});
      c.listen(ptMeasureProvider, (_, _) {});
      final ctl = c.read(ptSensorProvider.notifier);
      ctl.start();
      expect(c.read(ptSensorProvider).status, PtSensorStatus.starting);
      src.emit(100);
      await tester.pump();
      expect(c.read(ptSensorProvider).status, PtSensorStatus.live);
      expect(_deg(c), 100);
      // Nhiễu nhỏ: không đổi.
      src.emit(100.4);
      await tester.pump();
      expect(_deg(c), 100);
      // Lia thật: đổi.
      for (var i = 0; i < 12; i++) {
        src.emit(130);
        await tester.pump();
      }
      expect(_deg(c), greaterThan(120));
      ctl.stop();
    });

    testWidgets('mẫu null bị bỏ qua và hết hạn thì báo không đọc được', (
      tester,
    ) async {
      final (c, src, _) = _container();
      addTearDown(c.dispose);
      c.listen(ptSensorProvider, (_, _) {});
      c.read(ptSensorProvider.notifier).start();
      src.emit(null);
      await tester.pump(const Duration(seconds: 2));
      expect(c.read(ptSensorProvider).status, PtSensorStatus.starting);
      await tester.pump(const Duration(seconds: 3));
      expect(c.read(ptSensorProvider).status, PtSensorStatus.unavailable);
      // Bấm lại thì thử lần nữa.
      c.read(ptSensorProvider.notifier).start();
      expect(c.read(ptSensorProvider).status, PtSensorStatus.starting);
      c.read(ptSensorProvider.notifier).stop();
    });

    testWidgets('luồng báo lỗi thì chuyển sang dùng tay', (tester) async {
      final (c, src, _) = _container();
      addTearDown(c.dispose);
      c.listen(ptSensorProvider, (_, _) {});
      c.read(ptSensorProvider.notifier).start();
      src.controller.addError(StateError('sensor'));
      await tester.pump();
      expect(c.read(ptSensorProvider).status, PtSensorStatus.unavailable);
    });

    testWidgets('ổn định và nhiễu được báo đúng; Khóa chốt số đo rồi tắt', (
      tester,
    ) async {
      final (c, src, clock) = _container();
      addTearDown(c.dispose);
      c.listen(ptSensorProvider, (_, _) {});
      c.listen(ptMeasureProvider, (_, _) {});
      final ctl = c.read(ptSensorProvider.notifier);
      ctl.start();
      for (var i = 0; i < 40; i++) {
        clock.now = Duration(milliseconds: i * 40);
        src.emit(134.6);
        await tester.pump();
      }
      expect(c.read(ptSensorProvider).stable, isTrue);
      expect(c.read(ptSensorProvider).noisy, isFalse);
      src.emit(134.6, accuracy: 40);
      await tester.pump();
      expect(c.read(ptSensorProvider).noisy, isTrue);
      ctl.lock();
      expect(c.read(ptSensorProvider).status, PtSensorStatus.off);
      expect(_deg(c), 134.6);
      // Sau khi khóa, mẫu mới không làm đổi số đo.
      src.emit(10);
      await tester.pump();
      expect(_deg(c), 134.6);
    });

    testWidgets('Khóa khi chưa có mẫu thì không làm gì', (tester) async {
      final (c, _, _) = _container();
      addTearDown(c.dispose);
      c.listen(ptSensorProvider, (_, _) {});
      final ctl = c.read(ptSensorProvider.notifier);
      ctl.start();
      ctl.lock();
      expect(c.read(ptSensorProvider).status, PtSensorStatus.starting);
      ctl.stop();
      expect(c.read(ptSensorProvider).status, PtSensorStatus.off);
    });

    testWidgets('hủy provider thì ngừng nghe cảm biến', (tester) async {
      final (c, src, _) = _container();
      addTearDown(c.dispose);
      final sub = c.listen(ptSensorProvider, (_, _) {});
      c.read(ptSensorProvider.notifier).start();
      expect(src.controller.hasListener, isTrue);
      sub.close();
      await tester.pump(const Duration(milliseconds: 10));
      expect(src.controller.hasListener, isFalse);
    });
  });

  group('Thẻ và la bàn trên phần La Kinh', () {
    Future<(ProviderContainer, FakeHeadingSource)> pump(
      WidgetTester tester, {
      bool hasSensor = true,
    }) async {
      tester.view.physicalSize = const Size(780, 3200);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final (c, src, _) = _container(hasSensor: hasSensor);
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox());
        c.dispose();
      });
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: PtPartLakinh(onNext: () {}),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      return (c, src);
    }

    double turns(WidgetTester tester) =>
        tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns;

    testWidgets('bật → mặt la bàn xoay để hướng đo lên đỉnh, Khóa → dựng lại', (
      tester,
    ) async {
      final (c, src) = await pump(tester);
      expect(find.text('Bật la bàn điện thoại'), findsOneWidget);
      expect(turns(tester), closeTo(0, 1e-9));

      await tester.tap(find.text('Bật la bàn điện thoại'));
      await tester.pump();
      expect(find.text('Đang tìm cảm biến…'), findsOneWidget);

      src.emit(90);
      await tester.pump();
      expect(find.text('Khóa hướng'), findsOneWidget);
      expect(find.textContaining('Đang xoay theo điện thoại'), findsOneWidget);
      // Hướng 90° (Đông) ở đỉnh ⇒ quay mặt −90° = −0,25 vòng.
      expect(turns(tester), closeTo(-0.25, 1e-9));
      expect(_deg(c), 90);

      // Qua 0° đi đường ngắn (90° → 350° là lùi 100°), không quay ngược một vòng:
      // hướng 350° ≡ −10° nên mặt quay +10° ≈ +0,0278 vòng.
      for (var i = 0; i < 40; i++) {
        src.emit(350);
        await tester.pump();
      }
      expect(_deg(c), closeTo(350, 3));
      expect(turns(tester), closeTo(10 / 360, 0.02));
      src.emit(10);
      for (var i = 0; i < 40; i++) {
        src.emit(10);
        await tester.pump();
      }
      expect(turns(tester), closeTo(-10 / 360, 0.02));

      await tester.tap(find.text('Khóa hướng'));
      await tester.pump();
      expect(find.text('Bật la bàn điện thoại'), findsOneWidget);
      // Dựng thẳng về số vòng nguyên gần nhất.
      expect(turns(tester), closeTo(0, 1e-9));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('đang đo mà kéo thanh trượt hoặc bấm chip thì thôi theo máy', (
      tester,
    ) async {
      final (c, src) = await pump(tester);
      await tester.tap(find.text('Bật la bàn điện thoại'));
      await tester.pump();
      src.emit(45);
      await tester.pump();
      expect(c.read(ptSensorProvider).isLive, isTrue);
      await tester.tap(find.bySemanticsLabel('Tăng một độ'));
      await tester.pump();
      expect(c.read(ptSensorProvider).status, PtSensorStatus.off);
      expect(_deg(c), 46);
      src.emit(300);
      await tester.pump();
      expect(_deg(c), 46);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('chạm lên mặt la bàn khi đang đo không đổi số đo', (
      tester,
    ) async {
      final (c, src) = await pump(tester);
      await tester.tap(find.text('Bật la bàn điện thoại'));
      await tester.pump();
      src.emit(45);
      await tester.pump();
      final dial = tester.getCenter(find.byType(AnimatedRotation));
      await tester.tapAt(dial + const Offset(60, 0));
      await tester.pump();
      expect(c.read(ptSensorProvider).isLive, isTrue);
      expect(_deg(c), 45);
      c.read(ptSensorProvider.notifier).stop();
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('máy không có la bàn: thẻ báo và cho thử lại', (tester) async {
      await pump(tester, hasSensor: false);
      await tester.tap(find.text('Bật la bàn điện thoại'));
      await tester.pump();
      expect(find.text('Thử lại la bàn điện thoại'), findsOneWidget);
      expect(find.textContaining('kéo tay'), findsWidgets);
    });

    testWidgets('thẻ nhắc hiệu chuẩn khi tín hiệu nhiễu', (tester) async {
      final (c, src) = await pump(tester);
      await tester.tap(find.text('Bật la bàn điện thoại'));
      await tester.pump();
      src.emit(80, accuracy: 45);
      await tester.pump();
      expect(find.textContaining('hình số 8'), findsOneWidget);
      c.read(ptSensorProvider.notifier).stop();
      await tester.pump(const Duration(seconds: 1));
    });
  });
}
