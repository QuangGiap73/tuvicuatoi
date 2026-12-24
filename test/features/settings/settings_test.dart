import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/core/settings/app_settings.dart';
import 'package:tuvicuatoi/core/settings/app_settings_controller.dart';
import 'package:tuvicuatoi/core/settings/app_settings_store.dart';
import 'package:tuvicuatoi/core/widgets/heritage/falling_petals.dart';
import 'package:tuvicuatoi/core/widgets/heritage/heritage_controls.dart';
import 'package:tuvicuatoi/features/ai_chat/data/ai_chat_launcher_preference_store.dart';
import 'package:tuvicuatoi/features/settings/presentation/app_settings_page.dart';

class _MemoryStore implements AppSettingsStore {
  _MemoryStore([Map<String, String>? initial]) : data = {...?initial};
  final Map<String, String> data;
  bool failWrites = false;
  Completer<void>? gate; // giữ lệnh đọc để mô phỏng "đang nạp"

  @override
  Future<String?> read(String key) async {
    await gate?.future;
    return data[key];
  }

  @override
  Future<void> write(String key, String value) async {
    if (failWrites) throw Exception('disk full');
    data[key] = value;
  }
}

class _LauncherStore implements AiChatLauncherPreferenceStore {
  bool visible = true;
  @override
  Future<bool> readVisible() async => visible;
  @override
  Future<void> writeVisible(bool value) async => visible = value;
}

Future<void> _pumpFrames(WidgetTester tester, [int n = 5]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

ProviderContainer _container(_MemoryStore store) {
  final c = ProviderContainer(
    overrides: [appSettingsStoreProvider.overrideWithValue(store)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('AppSettingsController', () {
    test('chưa lưu gì: hoa rơi mặc định bật', () async {
      final c = _container(_MemoryStore());
      expect((await c.read(appSettingsProvider.future)).petalsEnabled, isTrue);
      expect(c.read(petalsEnabledProvider), isTrue);
    });

    test('đã lưu "false": hoa rơi tắt', () async {
      final c = _container(_MemoryStore({AppSettingsKeys.petals: 'false'}));
      await c.read(appSettingsProvider.future);
      expect(c.read(petalsEnabledProvider), isFalse);
    });

    test(
      'cài đặt đọc: mặc định 16px/Giấy Dó, nạp lại đúng và kẹp 15–20',
      () async {
        final fresh = _container(_MemoryStore());
        final defaults = await fresh.read(appSettingsProvider.future);
        expect(defaults.readerFontSize, 16);
        expect(defaults.readerNight, isFalse);

        final saved = _container(
          _MemoryStore({
            AppSettingsKeys.readerFontSize: '19',
            AppSettingsKeys.readerNight: 'true',
          }),
        );
        final loaded = await saved.read(appSettingsProvider.future);
        expect(loaded.readerFontSize, 19);
        expect(loaded.readerNight, isTrue);

        final wild = _container(
          _MemoryStore({AppSettingsKeys.readerFontSize: '99'}),
        );
        expect(
          (await wild.read(appSettingsProvider.future)).readerFontSize,
          20,
        );
      },
    );

    test('đổi cỡ chữ/nền đọc: lưu lại, ghi lỗi thì hoàn lại', () async {
      final store = _MemoryStore();
      final c = _container(store);
      await c.read(appSettingsProvider.future);
      final controller = c.read(appSettingsProvider.notifier);

      expect(await controller.setReaderFontSize(40), isTrue);
      expect(c.read(readerPrefsProvider).fontSize, 20);
      expect(await controller.setReaderNight(true), isTrue);
      expect(c.read(readerPrefsProvider).night, isTrue);
      expect(store.data[AppSettingsKeys.readerNight], 'true');

      store.failWrites = true;
      expect(await controller.setReaderNight(false), isFalse);
      expect(c.read(readerPrefsProvider).night, isTrue);
    });

    test('trong lúc đang nạp: coi như tắt (không nháy hoa lúc mở app)', () {
      final store = _MemoryStore()..gate = Completer<void>();
      final c = _container(store);
      c.listen(appSettingsProvider, (_, _) {});
      expect(c.read(petalsEnabledProvider), isFalse);
    });

    test('bật/tắt được lưu lại và nạp lại đúng', () async {
      final store = _MemoryStore();
      final c = _container(store);
      await c.read(appSettingsProvider.future);
      expect(
        await c.read(appSettingsProvider.notifier).setPetalsEnabled(false),
        isTrue,
      );
      expect(c.read(petalsEnabledProvider), isFalse);
      expect(store.data[AppSettingsKeys.petals], 'false');

      // Phiên mới (khởi động lại app) đọc lại đúng giá trị đã lưu.
      final again = _container(store);
      await again.read(appSettingsProvider.future);
      expect(again.read(petalsEnabledProvider), isFalse);
    });

    test('ghi lỗi: hoàn lại giá trị cũ và báo thất bại', () async {
      final store = _MemoryStore()..failWrites = true;
      final c = _container(store);
      await c.read(appSettingsProvider.future);
      final ok = await c
          .read(appSettingsProvider.notifier)
          .setPetalsEnabled(false);
      expect(ok, isFalse);
      expect(c.read(petalsEnabledProvider), isTrue);
    });
  });

  group('FallingPetals theo công tắc', () {
    Finder painted() => find.descendant(
      of: find.byType(FallingPetals),
      matching: find.byType(CustomPaint),
    );

    Future<ProviderContainer> pump(
      WidgetTester tester,
      _MemoryStore store,
    ) async {
      await tester.runAsync(HeritageArt.preload);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appSettingsStoreProvider.overrideWithValue(store)],
          child: const MaterialApp(
            home: Scaffold(body: Stack(children: [FallingPetals()])),
          ),
        ),
      );
      await _pumpFrames(tester);
      return ProviderScope.containerOf(
        tester.element(find.byType(FallingPetals)),
      );
    }

    testWidgets(
      'bật: có vẽ cánh hoa; tắt lúc đang chạy: ngừng vẽ; bật lại: vẽ lại',
      (tester) async {
        final c = await pump(tester, _MemoryStore());
        expect(painted(), findsWidgets);

        await c.read(appSettingsProvider.notifier).setPetalsEnabled(false);
        await _pumpFrames(tester);
        expect(painted(), findsNothing);

        await c.read(appSettingsProvider.notifier).setPetalsEnabled(true);
        await _pumpFrames(tester);
        expect(painted(), findsWidgets);
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets('đã lưu tắt: mở app lên không có hoa', (tester) async {
      await pump(tester, _MemoryStore({AppSettingsKeys.petals: 'false'}));
      expect(painted(), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      'hết đợt rơi: dừng hẳn, không còn khung hình nào được yêu cầu',
      (tester) async {
        await tester.runAsync(HeritageArt.preload);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appSettingsStoreProvider.overrideWithValue(_MemoryStore()),
            ],
            child: const MaterialApp(
              home: Scaffold(
                body: Stack(children: [FallingPetals(sessionSeconds: 1)]),
              ),
            ),
          ),
        );
        await _pumpFrames(tester, 40); // 4 giây > 1s rơi + 1,2s mờ dần
        expect(tester.binding.hasScheduledFrame, isFalse);
        await tester.pumpWidget(const SizedBox());
      },
    );
  });

  group('AppSettingsPage', () {
    late _MemoryStore store;
    late _LauncherStore launcher;

    Future<ProviderContainer> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 2000);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.runAsync(HeritageArt.preload);
      store = _MemoryStore();
      launcher = _LauncherStore();
      final List<Override> overrides = [
        appSettingsStoreProvider.overrideWithValue(store),
        aiChatLauncherPreferenceStoreProvider.overrideWithValue(launcher),
      ];
      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides,
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const AppSettingsPage()),
              ],
            ),
          ),
        ),
      );
      await _pumpFrames(tester);
      return ProviderScope.containerOf(
        tester.element(find.byType(AppSettingsPage)),
      );
    }

    Finder switchOf(String label) =>
        find.byWidgetPredicate((w) => w is HeritageSwitch && w.label == label);

    testWidgets('hiện đủ các mục và đánh dấu mục chưa có', (tester) async {
      await pump(tester);
      expect(find.text('Cài Đặt Ứng Dụng'), findsOneWidget);
      expect(find.text('Tiếng Việt'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Hiệu ứng cánh hoa sen rơi'), findsOneWidget);
      expect(find.text('Nút Chat AI nổi'), findsOneWidget);
      expect(find.text('Sắp có'), findsNWidgets(3));
    });

    testWidgets('công tắc hoa sen rơi: tắt rồi bật, được lưu xuống kho', (
      tester,
    ) async {
      final c = await pump(tester);
      expect(c.read(petalsEnabledProvider), isTrue);

      await tester.tap(switchOf('Hiệu ứng cánh hoa sen rơi'));
      await _pumpFrames(tester, 3);
      expect(c.read(petalsEnabledProvider), isFalse);
      expect(store.data[AppSettingsKeys.petals], 'false');

      await tester.tap(switchOf('Hiệu ứng cánh hoa sen rơi'));
      await _pumpFrames(tester, 3);
      expect(c.read(petalsEnabledProvider), isTrue);
      expect(store.data[AppSettingsKeys.petals], 'true');
    });

    testWidgets('A+ / A- đổi cỡ chữ đọc, được lưu và dừng ở 15–20px', (
      tester,
    ) async {
      final c = await pump(tester);
      await tester.ensureVisible(find.text('A+'));
      await _pumpFrames(tester, 2);
      expect(find.text('Hiện tại: 16px'), findsOneWidget);

      Future<void> tap(String label) async {
        await tester.tap(find.text(label));
        await _pumpFrames(tester, 3);
      }

      await tap('A+');
      expect(c.read(readerPrefsProvider).fontSize, 17);
      expect(store.data[AppSettingsKeys.readerFontSize], '17');
      expect(find.text('Hiện tại: 17px'), findsOneWidget);

      await tap('A-');
      await tap('A-');
      expect(c.read(readerPrefsProvider).fontSize, 15);

      // Đã chạm đáy: A- không còn tác dụng.
      await tap('A-');
      expect(c.read(readerPrefsProvider).fontSize, 15);
    });

    testWidgets('công tắc Chat AI nổi ghi vào kho riêng của nó', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(switchOf('Nút Chat AI nổi'));
      await _pumpFrames(tester, 3);
      expect(launcher.visible, isFalse);
    });

    testWidgets('chạm ngôn ngữ chưa hỗ trợ: báo sắp hỗ trợ', (tester) async {
      await pump(tester);
      await tester.tap(find.text('English'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Ngôn ngữ này sẽ sớm được hỗ trợ.'), findsOneWidget);
    });

    testWidgets('chạm mục chưa có: báo sắp ra mắt, không đổi gì', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.text('Nhạc nền thiền cổ điển'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('sẽ ra mắt'), findsOneWidget);
    });
  });
}
