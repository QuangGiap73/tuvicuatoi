import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/core/share/share_image.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_result_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/result/kd_share_button.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/share/kd_share_card.dart';

import 'kd_cast_flow_fakes.dart' show expectAccessible;
import 'kd_fixtures.dart';

const _question = 'Có nên nhận việc mới?';

class _Shared {
  final images = <Uint8List>[];
  final names = <String>[];
  Object? error;
}

late ProviderContainer _container;
late _Shared _shared;

Future<void> _pump(
  WidgetTester tester, {
  String fixture = 'cast_one_moving',
  String question = _question,
  Size size = const Size(390, 900),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _shared = _Shared();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        shareImageProvider.overrideWithValue((png, name) async {
          if (_shared.error != null) throw _shared.error!;
          _shared.images.add(png);
          _shared.names.add(name);
        }),
      ],
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: const MaterialApp(
          home: Scaffold(body: Center(child: KdShareButton())),
        ),
      ),
    ),
  );
  _container = ProviderScope.containerOf(
    tester.element(find.byType(KdShareButton)),
  );
  _container
      .read(kdResultProvider.notifier)
      .open(KdCast.fromBody(kdFixture(fixture)), question: question);
  await tester.pump();
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.byType(KdShareButton));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _share(WidgetTester tester) async {
  await tester.tap(find.text('Chia sẻ ảnh'));
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  narrowTests();
  accessibilityTests();
  testWidgets('mở bảng xem trước: có thẻ, nút chia sẻ, công tắc câu hỏi', (
    tester,
  ) async {
    await _pump(tester);
    await _openSheet(tester);
    expect(find.text('Xuất ảnh lá quẻ'), findsOneWidget);
    expect(find.byType(KdShareCard), findsOneWidget);
    expect(find.text('Chia sẻ ảnh'), findsOneWidget);
    expect(find.text('Kèm câu hỏi trong ảnh'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('mặc định không đưa câu hỏi vào thẻ; bật mới hiện', (
    tester,
  ) async {
    await _pump(tester);
    await _openSheet(tester);
    expect(find.textContaining(_question), findsNothing);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.textContaining(_question), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.textContaining(_question), findsNothing);
    await _unmount(tester);
  });

  testWidgets('không có câu hỏi thì không hiện công tắc', (tester) async {
    await _pump(tester, question: '');
    await _openSheet(tester);
    expect(find.text('Kèm câu hỏi trong ảnh'), findsNothing);
    await _unmount(tester);
  });

  testWidgets(
    'chia sẻ: tạo ảnh PNG đúng tỉ lệ 9:16 và chuyển cho hệ điều hành',
    (tester) async {
      await _pump(tester);
      await _openSheet(tester);
      await _share(tester);
      expect(_shared.images, hasLength(1));
      expect(_shared.names.single, endsWith('.png'));
      final png = _shared.images.single;
      // Chữ ký PNG và kích thước 1080×1920 (360×640 ở tỉ lệ 3).
      expect(png.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
      final data = ByteData.sublistView(png);
      expect(data.getUint32(16), 1080);
      expect(data.getUint32(20), 1920);
      await _unmount(tester);
    },
  );

  testWidgets('ảnh không phụ thuộc cỡ chữ hệ thống', (tester) async {
    await _pump(tester, textScale: 1.6);
    await _openSheet(tester);
    await _share(tester);
    final data = ByteData.sublistView(_shared.images.single);
    expect([data.getUint32(16), data.getUint32(20)], [1080, 1920]);
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });

  testWidgets('chia sẻ lỗi thì báo nhẹ nhàng, nút dùng lại được', (
    tester,
  ) async {
    await _pump(tester);
    await _openSheet(tester);
    _shared.error = StateError('boom');
    await _share(tester);
    expect(find.textContaining('Chưa xuất được ảnh'), findsOneWidget);
    expect(find.text('Chia sẻ ảnh'), findsOneWidget);
    _shared.error = null;
    await tester.pump(const Duration(seconds: 5));
    await _share(tester);
    expect(_shared.images, hasLength(1));
    await _unmount(tester);
  });

  for (final fixture in [
    'cast_static',
    'cast_all_moving',
    'cast_mai_hoa_time',
  ]) {
    testWidgets('thẻ dựng được cho $fixture, màn nhỏ 320×568', (tester) async {
      await _pump(tester, fixture: fixture, size: const Size(320, 568));
      await _openSheet(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await _unmount(tester);
    });
  }
}

void accessibilityTests() {
  testWidgets('trợ năng: bảng chia sẻ đạt chuẩn vùng chạm và nhãn', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    await _openSheet(tester);
    await expectAccessible(tester);
    handle.dispose();
    await _unmount(tester);
  });
}

void narrowTests() {
  testWidgets('bảng chia sẻ không tràn ở 288×568, chữ lớn 1.6×', (
    tester,
  ) async {
    await _pump(tester, size: const Size(288, 568), textScale: 1.6);
    await _openSheet(tester);
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });
}
