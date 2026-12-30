import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/settings/app_settings_store.dart';
import 'package:tuvicuatoi/core/widgets/heritage/falling_petals.dart';

class _MemoryStore implements AppSettingsStore {
  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}
}

Widget _host({
  double sessionSeconds = 14,
  bool tickerMode = true,
  bool disableAnimations = false,
}) => ProviderScope(
  overrides: [appSettingsStoreProvider.overrideWithValue(_MemoryStore())],
  child: MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: TickerMode(
        enabled: tickerMode,
        child: Scaffold(
          body: Stack(
            children: [FallingPetals(sessionSeconds: sessionSeconds)],
          ),
        ),
      ),
    ),
  ),
);

/// Các cánh hoa đang có (đọc từ lớp vẽ, không có API công khai).
List<dynamic> _petals(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(FallingPetals),
      matching: find.byType(CustomPaint),
    ),
  );
  // ignore: avoid_dynamic_calls
  return (paint.painter! as dynamic).field.petals as List<dynamic>;
}

// ignore: avoid_dynamic_calls
double _y(dynamic petal) => petal.y as double;

double _fade(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(FallingPetals),
      matching: find.byType(CustomPaint),
    ),
  );
  // ignore: avoid_dynamic_calls
  return (paint.painter! as dynamic).field.fade as double;
}

/// Dựng xong và đợi cài đặt (hoa rơi bật / tắt) nạp xong.
Future<void> _start(WidgetTester tester, Widget host) async {
  await tester.pumpWidget(host);
  await tester.pump();
  await tester.pump();
}

Future<void> _seconds(WidgetTester tester, double seconds) async {
  final ticks = (seconds * 1000 / 33).round();
  for (var i = 0; i < ticks; i++) {
    await tester.pump(const Duration(milliseconds: 33));
  }
}

void main() {
  testWidgets('cánh hoa rơi đúng tốc độ như trước: vy × 60 điểm mỗi giây', (
    tester,
  ) async {
    await _start(tester, _host());
    final petals = _petals(tester);
    expect(petals, isNotEmpty);
    final before = [for (final p in petals) _y(p)];
    await _seconds(tester, 1);
    var checked = 0;
    for (var i = 0; i < petals.length; i++) {
      // ignore: avoid_dynamic_calls
      final vy = petals[i].vy as double;
      final moved = _y(petals[i]) - before[i];
      // Bỏ cánh vừa chạm đáy và quay lên đầu trang trong giây đó.
      if (moved < 0) continue;
      expect(moved, closeTo(vy * 60, vy * 60 * .12 + .5));
      checked++;
    }
    expect(checked, greaterThan(petals.length ~/ 2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('chỉ phát sinh ~30 khung hình mỗi giây, không phải 60', (
    tester,
  ) async {
    await _start(tester, _host());
    var frames = 0;
    tester.binding.addPersistentFrameCallback((_) => frames++);
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(microseconds: 16667));
    }
    expect(frames, inInclusiveRange(27, 33));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hết đợt rơi: mờ dần, dừng hẳn và không còn khung hình nào', (
    tester,
  ) async {
    await _start(tester, _host(sessionSeconds: 1));
    await _seconds(tester, 1.6);
    expect(_fade(tester), lessThan(1), reason: 'đang mờ dần');
    await _seconds(tester, 2);
    expect(_fade(tester), 0);
    var frames = 0;
    tester.binding.addPersistentFrameCallback((_) => frames++);
    await tester.pump(const Duration(seconds: 5));
    expect(frames, 0, reason: 'xong đợt: không đánh thức bộ vẽ nữa');
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('xuống nền thì đứng yên, trở lại thì rơi tiếp', (tester) async {
    await _start(tester, _host());
    final petals = _petals(tester);
    await _seconds(tester, .5);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    final frozen = [for (final p in petals) _y(p)];
    await tester.pump(const Duration(seconds: 3));
    expect([for (final p in petals) _y(p)], frozen);
    expect(tester.binding.hasScheduledFrame, isFalse);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _seconds(tester, .5);
    expect([for (final p in petals) _y(p)], isNot(frozen));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('bị màn khác che thì đứng yên; hiện lại thì bắt đầu đợt mới', (
    tester,
  ) async {
    await _start(tester, _host(sessionSeconds: 1));
    await _seconds(tester, 3);
    expect(_fade(tester), 0, reason: 'đợt đầu đã hết');

    await _start(tester, _host(sessionSeconds: 1, tickerMode: false));
    final hidden = [for (final p in _petals(tester)) _y(p)];
    await tester.pump(const Duration(seconds: 2));
    expect([for (final p in _petals(tester)) _y(p)], hidden);

    await _start(tester, _host(sessionSeconds: 1));
    expect(_fade(tester), 1, reason: 'hiện lại: đợt mới, cánh hoa rõ trở lại');
    await _seconds(tester, .5);
    expect([for (final p in _petals(tester)) _y(p)], isNot(hidden));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('giảm chuyển động: không có cánh hoa, không có hẹn giờ', (
    tester,
  ) async {
    await _start(tester, _host(disableAnimations: true));
    expect(
      find.descendant(
        of: find.byType(FallingPetals),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
    await tester.pump(const Duration(seconds: 2));
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pumpWidget(const SizedBox());
  });
}
