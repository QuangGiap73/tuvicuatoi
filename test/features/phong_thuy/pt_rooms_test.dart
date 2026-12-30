import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/core/theme/mystic_theme.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/phong_thuy/data/phong_thuy_repository.dart';
import 'package:tuvicuatoi/features/phong_thuy/data/pt_heading_source.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_request.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_room_meta.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/pages/pt_hub_page.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_analysis_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_hub_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_rooms_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/state/pt_hub_state.dart';

import 'pt_fake_repository.dart';
import 'pt_sensor_test.dart' show FakeHeadingSource;

class _Guest extends AuthController {
  @override
  Future<AuthSession?> build() async => null;
}

Future<FakeHeadingSource> _pump(
  WidgetTester tester, {
  String fixture = 'analyze_full',
  Size size = const Size(390, 3200),
  double scale = 1,
  int failures = 0,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final source = FakeHeadingSource();
  final repo = FakePtRepository(fixture: fixture)..failures = failures;
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const PtHubPage(initialPart: PtHubPart.rooms),
      ),
    ],
  );
  var now = Duration.zero;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(_Guest.new),
        phongThuyRepositoryProvider.overrideWithValue(repo),
        ptAnalyzeDebounceProvider.overrideWithValue(Duration.zero),
        ptHeadingSourceProvider.overrideWithValue(source),
        ptClockProvider.overrideWithValue(
          () => now += const Duration(milliseconds: 100),
        ),
      ],
      child: MediaQuery(
        data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
        child: MaterialApp.router(
          theme: MysticTheme.dark,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return source;
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(PtHubPage)));

double _house(WidgetTester tester) =>
    _container(tester).read(ptMeasureProvider).facingDeg;

double _roomDeg(WidgetTester tester) =>
    _container(tester).read(ptRoomDegreeProvider);

List<PtRoomMeasurement> _locked(WidgetTester tester) =>
    _container(tester).read(ptRoomsProvider).measurements;

Finder _room(PtRoomType room) => find.byKey(ValueKey('pt-room-${room.api}'));

Finder get _lockButton => find.byKey(const ValueKey('pt-room-lock'));

Finder _inResult(String text) => find.descendant(
  of: find.byKey(const ValueKey('pt-room-result')),
  matching: find.textContaining(text),
);

void main() {
  testWidgets('mặc định: phòng khách đo theo hướng nhà, chưa chốt gì', (
    tester,
  ) async {
    await _pump(tester);
    expect(
      find.text('Đo La Bàn & Đánh Giá Từng Phòng Riêng Biệt'),
      findsOneWidget,
    );
    expect(find.textContaining('đã chốt (Nam · 180°)'), findsOneWidget);
    expect(find.text('Đã đo 0/5 phòng'), findsOneWidget);
    expect(find.text('Chưa đo'), findsNWidgets(5));
    expect(find.text('Cách đo Phòng khách:'), findsOneWidget);
    expect(find.textContaining('Lưu ý nhỏ:'), findsNothing);
    expect(_inResult('Xem trước theo góc đang chọn · Phòng khách'), findsOne);
    expect(_inResult('Phòng khách hướng Nam nên cân chỉnh nhẹ'), findsOne);
    expect(_inResult('Chưa hợp tuổi'), findsOne);
    expect(_inResult('Gợi ý góc xoay hợp tuổi gần nhất:'), findsOne);
    expect(
      _inResult('Xoay sang Tây Nam (~225°, lệch khoảng 45° về bên phải)'),
      findsOne,
    );
    expect(
      find.text('Bảng tổng hợp các phòng đã đo (0/5 phòng)'),
      findsOneWidget,
    );
    expect(find.textContaining('Xem tư vấn chi tiết'), findsNothing);
    expect(find.text('Xóa số đo'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('chốt, đổi phòng, chip hướng: hướng nhà không đổi', (
    tester,
  ) async {
    await _pump(tester);
    await _tap(tester, _lockButton);
    expect(_inResult('Kết quả đã chốt · Phòng khách'), findsOne);
    expect(find.text('Đã chốt · 180°'), findsOneWidget);
    expect(find.text('Đã đo 1/5 phòng'), findsOneWidget);
    expect(find.text('Đã đo 1/5 phòng: Phòng khách 180°'), findsOneWidget);

    await _tap(tester, _room(PtRoomType.kitchen));
    expect(_roomDeg(tester), 180, reason: 'phòng chưa đo lấy theo hướng nhà');
    expect(find.textContaining('Lưu ý nhỏ:'), findsOneWidget);
    await _tap(tester, find.text('Tây 270°'));
    expect(_inResult('Phòng bếp hướng Tây rất thuận lợi'), findsOne);
    expect(_inResult('Hợp tuổi bạn'), findsWidgets);
    expect(_inResult('Gợi ý góc xoay'), findsNothing);
    await _tap(tester, _lockButton);
    expect(_locked(tester), const [
      PtRoomMeasurement(roomType: PtRoomType.livingRoom, degree: 180),
      PtRoomMeasurement(roomType: PtRoomType.kitchen, degree: 270),
    ]);
    expect(_house(tester), 180);

    // Quay lại phòng khách thì thấy đúng số đã chốt.
    await _tap(tester, _room(PtRoomType.livingRoom));
    expect(_roomDeg(tester), 180);
    expect(_inResult('Kết quả đã chốt · Phòng khách'), findsOne);
    // Chỉnh góc chưa chốt thì chỉ là xem trước; đổi phòng là bỏ.
    await _tap(tester, find.text('Đông 90°'));
    expect(_inResult('Xem trước theo góc đang chọn'), findsOne);
    await _tap(tester, _room(PtRoomType.kitchen));
    await _tap(tester, _room(PtRoomType.livingRoom));
    expect(_roomDeg(tester), 180);
    await _unmount(tester);
  });

  testWidgets('xóa số đo giữ nguyên góc đang xem', (tester) async {
    await _pump(tester);
    await _tap(tester, find.text('TN 225°'));
    await _tap(tester, _lockButton);
    await _tap(tester, find.text('Xóa số đo'));
    expect(_locked(tester), isEmpty);
    expect(_roomDeg(tester), 225);
    expect(find.text('Đã đo 0/5 phòng'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('gõ độ rồi bấm Chốt ngay (chưa bấm Xong) vẫn đúng số', (
    tester,
  ) async {
    await _pump(tester);
    final field = find.descendant(
      of: find.byKey(const ValueKey('pt-room-field-living_room')),
      matching: find.byType(TextField),
    );
    await tester.ensureVisible(field);
    await tester.enterText(field, '134,5');
    await tester.pump();
    await _tap(tester, _lockButton);
    expect(_locked(tester).single.degree, 134.5);
    expect(_house(tester), 180);

    // Đổi phòng khi ô đang có chữ dở: không mang sang phòng khác.
    await tester.enterText(field, '12');
    await _tap(tester, _room(PtRoomType.bedroom));
    expect(_roomDeg(tester), 180);
    await _unmount(tester);
  });

  testWidgets('bấm dòng ở bảng tổng hợp mở lại phòng đó', (tester) async {
    await _pump(tester);
    await _tap(tester, _room(PtRoomType.altar));
    await _tap(tester, _lockButton);
    await _tap(tester, _room(PtRoomType.livingRoom));
    await _tap(tester, find.byKey(const ValueKey('pt-room-row-altar')));
    expect(_container(tester).read(ptRoomsProvider).selected, PtRoomType.altar);
    expect(_inResult('Kết quả đã chốt · Bàn thờ'), findsOne);
    await _unmount(tester);
  });

  testWidgets('số đo phòng giữ khi đổi phần; nút sang Tư Vấn', (tester) async {
    await _pump(tester);
    await _tap(tester, _lockButton);
    await _tap(tester, find.text('Xem tư vấn chi tiết theo 1 phòng đã đo →'));
    expect(find.text('Tư Vấn Đời Thường'), findsOneWidget);
    await _tap(tester, find.text('3. Phòng'));
    expect(find.text('Đã đo 1/5 phòng'), findsOneWidget);
    expect(_locked(tester).single.degree, 180);
    await _unmount(tester);
  });

  testWidgets('đo bằng điện thoại: chỉ phòng đổi, chốt thì tắt cảm biến', (
    tester,
  ) async {
    final source = await _pump(tester);
    await _tap(tester, find.text('Bật la bàn điện thoại'));
    source.emit(93.4);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_roomDeg(tester), 93.4);
    expect(_house(tester), 180, reason: 'đo phòng không đổi hướng nhà');
    expect(find.textContaining('Đang đo Phòng khách (93,4°)'), findsOneWidget);

    await _tap(tester, find.text('Chốt hướng'));
    expect(_locked(tester).single.degree, closeTo(93.4, 0.05));
    expect(source.controller.hasListener, isFalse);
    expect(find.text('Bật la bàn điện thoại'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('đổi phòng, chỉnh tay hay đổi phần đều tắt cảm biến', (
    tester,
  ) async {
    final source = await _pump(tester);
    Future<void> start() async {
      await _tap(tester, find.text('Bật la bàn điện thoại'));
      expect(source.controller.hasListener, isTrue);
    }

    await start();
    await _tap(tester, _room(PtRoomType.bedroom));
    expect(source.controller.hasListener, isFalse);

    await start();
    await _tap(tester, find.text('Đông 90°'));
    expect(source.controller.hasListener, isFalse);

    await start();
    await _tap(tester, find.text('1. La Kinh'));
    await tester.pump();
    expect(source.controller.hasListener, isFalse);

    // Cảm biến đo hướng nhà cũng không chạy tiếp sang phần Phòng.
    await _tap(tester, find.text('Bật la bàn điện thoại'));
    expect(source.controller.hasListener, isTrue);
    await _tap(tester, find.text('3. Phòng'));
    await tester.pump();
    expect(source.controller.hasListener, isFalse);
    await _unmount(tester);
  });

  testWidgets('Chuyên sâu: tóm tắt học thuật và dòng bảng có Sơn', (
    tester,
  ) async {
    await _pump(tester);
    await _tap(tester, find.text('Chuyên sâu'));
    expect(_inResult('Phòng khách đo 180° · Sơn Ngọ'), findsOne);
    expect(_inResult('Bát Trạch (Càn - '), findsOne);
    expect(_inResult('Huyền Không Vận 8: Sơn 8 · Vận 3 · Hướng 8.'), findsOne);
    expect(_inResult('Phương án xoay gần nhất về 4 phương Cát:'), findsOne);
    expect(_inResult('(cung Khôn).'), findsOne);
    await _tap(tester, find.text('Tây 270°'));
    await _tap(tester, _lockButton);
    expect(find.textContaining('Sơn Dậu · '), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('khách chưa có ngày sinh: không chấm hợp tuổi, mời thêm', (
    tester,
  ) async {
    await _pump(tester, fixture: 'analyze_no_birth');
    expect(find.text('Hợp tuổi bạn'), findsNothing);
    expect(find.text('Chưa hợp tuổi'), findsNothing);
    expect(_inResult('Gợi ý góc xoay'), findsNothing);
    await _tap(tester, find.text('Thêm ngày sinh để xem hợp tuổi →'));
    expect(find.text('Thông tin nhà'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('mất mạng: báo lỗi, vẫn đo và chốt được, thử lại thì có điểm', (
    tester,
  ) async {
    await _pump(tester, failures: 1);
    expect(find.byKey(const ValueKey('pt-room-result')), findsNothing);
    expect(find.text('Thử lại'), findsOneWidget);
    await _tap(tester, _lockButton);
    expect(find.text('Đã đo 1/5 phòng: Phòng khách 180°'), findsOneWidget);
    await _tap(tester, find.text('Thử lại'));
    expect(find.byKey(const ValueKey('pt-room-result')), findsOneWidget);
    await _unmount(tester);
  });

  for (final width in [288.0, 360.0, 412.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('không tràn ở rộng ${width.toInt()}, chữ ×$scale', (
        tester,
      ) async {
        final source = await _pump(
          tester,
          size: Size(width, 5200),
          scale: scale,
        );
        for (final room in PtRoomType.values) {
          await _tap(tester, _room(room));
          await _tap(tester, _lockButton);
        }
        expect(tester.takeException(), isNull);
        await _tap(tester, find.text('Chuyên sâu'));
        await _tap(tester, find.text('Bật la bàn điện thoại'));
        source.emit(200, accuracy: 40);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        await _unmount(tester);
      });
    }
  }
}
