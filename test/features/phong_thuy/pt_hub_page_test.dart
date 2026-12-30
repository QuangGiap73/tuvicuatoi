import 'dart:ui' show Tristate;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/phong_thuy/data/phong_thuy_repository.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/pages/pt_hub_page.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_analysis_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/widgets/pt_hub_header.dart';
import 'package:tuvicuatoi/features/phong_thuy/state/pt_hub_state.dart';

import 'pt_fake_repository.dart';

class _Guest extends AuthController {
  @override
  Future<AuthSession?> build() async => null;
}

late GoRouter _router;

Future<void> _pump(
  WidgetTester tester, {
  String location = '/',
  Size size = const Size(390, 800),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: '/',
        builder: (_, state) => PtHubPage(
          initialPart: PtHubPart.fromKey(state.uri.queryParameters['part']),
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(_Guest.new),
        phongThuyRepositoryProvider.overrideWithValue(FakePtRepository()),
        ptAnalyzeDebounceProvider.overrideWithValue(Duration.zero),
      ],
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp.router(routerConfig: _router),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _goPart(WidgetTester tester, PtHubPart part) async {
  final cell = find.text(part.line1, skipOffstage: false);
  await tester.ensureVisible(cell);
  await tester.pump();
  await tester.tap(cell);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('mở ở phần 1, có đủ 5 phần và tiêu đề đúng', (tester) async {
    await _pump(tester);
    for (final p in PtHubPart.values) {
      expect(find.text(p.line1), findsOneWidget);
    }
    expect(find.text('La Bàn & Hướng Nhà'), findsOneWidget);
    expect(find.text('Bắc trên'), findsOneWidget);
    expect(find.text('Phổ thông'), findsOneWidget);
    await tester.pump();
    expect(
      find.byType(PtScoreChip),
      findsOneWidget,
      reason: 'có kết quả phân tích thì hiện chip điểm',
    );
    await _unmount(tester);
  });

  testWidgets('chuyển 5 phần: tiêu đề đổi và công tắc theo từng phần', (
    tester,
  ) async {
    await _pump(tester);
    // (phần, tiêu đề phổ thông, có Bắc/Nam, có Phổ thông/Chuyên sâu)
    final expected = [
      (PtHubPart.cuuCung, 'Bản Đồ 9 Góc Nhà', true, true),
      (PtHubPart.rooms, 'Đo Từng Phòng', false, true),
      (PtHubPart.loanDau, '12 Lỗi Không Gian', false, false),
      (PtHubPart.advisor, 'Tư Vấn Đời Thường', false, false),
      (PtHubPart.lakinh, 'La Bàn & Hướng Nhà', true, true),
    ];
    for (final (part, title, orientation, viewMode) in expected) {
      await _goPart(tester, part);
      expect(find.text(title), findsOneWidget, reason: part.name);
      expect(
        find.text('Bắc trên'),
        orientation ? findsOneWidget : findsNothing,
        reason: '${part.name}: công tắc chiều la bàn',
      );
      expect(
        find.text('Chuyên sâu'),
        viewMode ? findsOneWidget : findsNothing,
        reason: '${part.name}: công tắc chế độ xem',
      );
    }
    await _unmount(tester);
  });

  testWidgets('chế độ Chuyên sâu và Nam trên giữ nguyên khi đổi phần', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Chuyên sâu'));
    await tester.pump();
    expect(find.text('La Kinh & Cửu Cung'), findsOneWidget);
    expect(find.text('LOAN ĐẦU · BÁT TRẠCH · HUYỀN KHÔNG'), findsOneWidget);
    await tester.tap(find.text('Nam trên'));
    await tester.pump();

    await _goPart(tester, PtHubPart.rooms);
    expect(find.text('Đo Từng Phòng'), findsOneWidget);
    expect(
      find.text('Chuyên sâu'),
      findsOneWidget,
      reason: 'công tắc vẫn ở chế độ đã chọn',
    );
    await _goPart(tester, PtHubPart.cuuCung);
    expect(find.text('Bản Đồ 9 Cung & Mệnh'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('nút "phần kế tiếp" chuyển sang phần sau, phần cuối không có', (
    tester,
  ) async {
    await _pump(tester);
    await tester.ensureVisible(find.text('Xem Bản Đồ 9 Góc Nhà →'));
    await tester.tap(find.text('Xem Bản Đồ 9 Góc Nhà →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Bản Đồ 9 Góc Nhà'), findsOneWidget);

    await _goPart(tester, PtHubPart.advisor);
    expect(find.textContaining('→'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('đường dẫn ?part= mở đúng phần, giá trị lạ về phần 1', (
    tester,
  ) async {
    await _pump(tester, location: '/?part=tu-van');
    expect(find.text('Tư Vấn Đời Thường'), findsOneWidget);
    await _unmount(tester);
    await _pump(tester, location: '/?part=khong-co');
    expect(find.text('La Bàn & Hướng Nhà'), findsOneWidget);
    expect(PtHubPart.fromKey('ban-do'), PtHubPart.cuuCung);
    expect(PtHubPart.fromKey(null), PtHubPart.lakinh);
    await _unmount(tester);
  });

  testWidgets('nút quay lại: về phần mở đầu trước, rồi mới rời trang', (
    tester,
  ) async {
    await _pump(tester);
    await _goPart(tester, PtHubPart.loanDau);
    expect(find.text('12 Lỗi Không Gian'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('La Bàn & Hướng Nhà'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('chip điểm hiện đúng chữ và đọc được bằng trình đọc màn hình', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PtHubHeader(
            part: PtHubPart.lakinh,
            mode: PtViewMode.friendly,
            score: 77,
            scoreSuffix: 'Nam',
          ),
        ),
      ),
    );
    expect(find.text('77/100 · Nam'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Điểm hài hòa 77 trên 100, hướng Nam'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('các phần là nút có nhãn và trạng thái đã chọn', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    for (final p in PtHubPart.values) {
      expect(find.bySemanticsLabel(p.semanticLabel), findsOneWidget);
    }
    final selected = tester.getSemantics(
      find.bySemanticsLabel(PtHubPart.lakinh.semanticLabel),
    );
    expect(selected.flagsCollection.isSelected, Tristate.isTrue);
    handle.dispose();
    await _unmount(tester);
  });

  for (final width in [288.0, 320.0, 360.0, 412.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('không tràn ở ${width.toInt()}px, chữ $scale×', (
        tester,
      ) async {
        await _pump(tester, size: Size(width, 700), textScale: scale);
        for (final p in PtHubPart.values) {
          await _goPart(tester, p);
          expect(tester.takeException(), isNull, reason: '${p.name} $width');
        }
        await _unmount(tester);
      });
    }
  }

  testWidgets('chữ lớn: phần được chọn luôn nằm trong thanh cuộn ngang', (
    tester,
  ) async {
    await _pump(tester, size: const Size(320, 700), textScale: 1.6);
    await _goPart(tester, PtHubPart.advisor);
    final rect = tester.getRect(find.text(PtHubPart.advisor.line1));
    expect(rect.right, lessThanOrEqualTo(320));
    expect(rect.left, greaterThanOrEqualTo(0));
    await _unmount(tester);
  });
}
