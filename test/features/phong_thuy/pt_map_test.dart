import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/core/theme/mystic_theme.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/phong_thuy/data/phong_thuy_repository.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_analysis.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_map_advice.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_map_texts.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/pages/pt_hub_page.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_analysis_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/state/pt_hub_state.dart';

import 'pt_fake_repository.dart';
import 'pt_fixtures.dart';

class _Guest extends AuthController {
  @override
  Future<AuthSession?> build() async => null;
}

Map<String, dynamic> _data(String fixture) =>
    Map<String, dynamic>.from(ptAnalyzeResponse(fixture)['data'] as Map);

PtAnalysis _analysis(
  String fixture, [
  void Function(Map<String, dynamic> json)? edit,
]) {
  final json = _data(fixture);
  edit?.call(json);
  return PtAnalysis.fromJson(json);
}

Map<String, dynamic> _sub(Map<String, dynamic> json, String key) =>
    json[key] = Map<String, dynamic>.from(json[key] as Map);

Future<FakePtRepository> _pump(
  WidgetTester tester, {
  String fixture = 'analyze_full',
  Size size = const Size(390, 2600),
  double scale = 1,
  void Function(FakePtRepository repo)? setup,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final repo = FakePtRepository(fixture: fixture);
  setup?.call(repo);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const PtHubPage(initialPart: PtHubPart.cuuCung),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(_Guest.new),
        phongThuyRepositoryProvider.overrideWithValue(repo),
        ptAnalyzeDebounceProvider.overrideWithValue(Duration.zero),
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
  return repo;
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
  await tester.pump(const Duration(milliseconds: 300));
}

Finder _cell(String palace) => find.byKey(ValueKey('pt-cell-$palace'));

Finder _inDetail(String text) => find.descendant(
  of: find.byKey(const ValueKey('pt-map-detail')),
  matching: find.textContaining(text, findRichText: true),
);

Finder _inCell(String palace, String text) =>
    find.descendant(of: _cell(palace), matching: find.text(text));

void main() {
  group('Gợi ý sắp xếp (luật của web)', () {
    test('vận nhà tốt nhưng cửa không hợp tuổi: giữ cửa, xoay đồ đạc', () {
      final a = _analysis('analyze_full');
      final friendly = ptMapAdvice(a, researcher: false);
      expect(friendly, hasLength(1));
      expect(friendly.single, contains('Cửa chính hướng Nam'));
      expect(friendly.single, contains('Tây, Tây Nam, Đông Bắc, Tây Bắc'));
      expect(friendly.single, contains('Không cần sửa cửa'));
      final researcher = ptMapAdvice(a, researcher: true);
      expect(researcher.single, startsWith('Chênh lệch giữa Vận nhà'));
    });

    test('cửa hợp tuổi nhưng vận nhà chưa tốt', () {
      final a = _analysis('analyze_full', (j) {
        _sub(j, 'huyenKhong')['patternCodes'] = <String>[];
        _sub(j, 'batTrachHouseMatch')['isAuspicious'] = true;
      });
      expect(
        ptMapAdvice(a, researcher: false).single,
        contains('rất hợp tuổi bạn'),
      );
      expect(
        ptMapAdvice(a, researcher: true).single,
        allOf(startsWith('Hướng cửa hợp tuổi'), contains('(Vận 8)')),
      );
    });

    test('khách chưa nhập ngày sinh: không có gợi ý theo tuổi', () {
      final a = _analysis('analyze_no_birth');
      expect(ptMapAdvice(a, researcher: false), isEmpty);
      expect(ptMapAdvice(a, researcher: true), isEmpty);
    });

    test('số đo sát Không Vong thì nhắc đo lại', () {
      final a = _analysis('analyze_khong_vong');
      expect(
        ptMapAdvice(a, researcher: false),
        contains(contains('Số đo 187,5° đang nằm sát ranh giới')),
      );
      expect(
        ptMapAdvice(a, researcher: true),
        contains(contains('(Tiểu Không Vong)')),
      );
    });

    test('cận Kiêm (không Không Vong) chỉ nhắc ở Chuyên sâu', () {
      final a = _analysis('analyze_no_birth', (j) {
        final compass = _sub(_sub(j, 'huyenKhong'), 'compass');
        compass['lineStatus'] = 'WARNING_KIEM';
        compass['khongVong'] = null;
        compass['kiemMountain'] = 'Mùi';
        compass['offsetFromCenterDeg'] = -5.5;
      });
      expect(ptMapAdvice(a, researcher: false), isEmpty);
      expect(
        ptMapAdvice(a, researcher: true).single,
        contains('lệch nhẹ 5,5° về phía Mùi'),
      );
    });

    test('lỗi bố cục nặng được nhắc xử lý trước', () {
      final a = _analysis('analyze_female_van9');
      expect(
        ptMapAdvice(a, researcher: false).first,
        startsWith('Nên ưu tiên xử lý trước'),
      );
      expect(
        ptMapAdvice(a, researcher: true).first,
        startsWith('Ưu tiên Tầng 1'),
      );
    });

    test('chữ phụ: nhóm mệnh viết hoa, mô tả hợp tuổi theo danh sách', () {
      expect(ptGroupLabel('Tây tứ mệnh'), 'Tây Tứ Mệnh');
      expect(ptGroupLabel(''), '');
      expect(ptAgeOtherDesc(const []), isNot(contains('(')));
      expect(ptAgeOtherDesc(const ['Tây']), contains('bạn (Tây) —'));
    });
  });

  group('Bản đồ 9 góc trên trang', () {
    testWidgets('tóm tắt, 9 ô, thứ tự Bắc trên rồi Nam trên', (tester) async {
      await _pump(tester);
      expect(find.text('4 HƯỚNG HỢP TUỔI BẠN'), findsOneWidget);
      expect(find.text('Mặt tiền: Nam (180°)'), findsOneWidget);
      expect(find.textContaining('Lưng nhà: Bắc'), findsOneWidget);
      for (final p in ['Càn', 'Khảm', 'Cấn', 'Đoài', 'Trung', 'Chấn', 'Khôn']) {
        expect(_cell(p), findsOneWidget, reason: p);
      }
      Offset at(String p) => tester.getTopLeft(_cell(p));
      expect(at('Càn').dy, at('Cấn').dy);
      expect(at('Càn').dx, lessThan(at('Khảm').dx));
      expect(at('Khảm').dy, lessThan(at('Ly').dy), reason: 'Bắc ở trên');
      expect(_inCell('Ly', 'MẶT TIỀN'), findsOneWidget);
      expect(_inCell('Khảm', 'LƯNG NHÀ'), findsOneWidget);
      expect(_inCell('Trung', 'Giữa nhà'), findsOneWidget);
      // Gia chủ Càn: cung Đoài là hướng hợp, cung Ly thì không.
      expect(_inCell('Đoài', 'Hợp tuổi bạn'), findsOneWidget);
      expect(_inCell('Ly', 'Ưu tiên góc khác'), findsOneWidget);
      expect(_inCell('Trung', 'Hợp tuổi bạn'), findsNothing);

      await _tap(tester, find.text('Nam trên'));
      expect(at('Ly').dy, lessThan(at('Khảm').dy), reason: 'Nam ở trên');
      expect(at('Tốn').dx, lessThan(at('Ly').dx));
      expect(find.textContaining('Trên = Nam'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('chi tiết mặc định là mặt tiền, chạm ô khác thì đổi', (
      tester,
    ) async {
      await _pump(tester);
      expect(_inDetail('Phía Nam — Mặt tiền nhà'), findsOneWidget);
      expect(_inDetail('Nên bố trí:'), findsOneWidget);
      expect(_inDetail('Không thuộc 4 hướng hợp tuổi bạn'), findsOneWidget);

      await _tap(tester, _cell('Khảm'));
      expect(_inDetail('Phía Bắc — Lưng nhà'), findsOneWidget);

      await _tap(tester, _cell('Đoài'));
      expect(_inDetail('Phía Tây'), findsOneWidget);
      expect(_inDetail('Hướng này hợp tuổi bạn'), findsOneWidget);

      await _tap(tester, _cell('Trung'));
      expect(_inDetail('Giữa nhà (Tâm điểm nhà)'), findsOneWidget);
      expect(_inDetail('Độ hợp tuổi:'), findsNothing);
      await _unmount(tester);
    });

    testWidgets('Chuyên sâu: sao từng ô, chi tiết, thần sát và khuyến nghị', (
      tester,
    ) async {
      await _pump(tester);
      expect(find.textContaining('Thông Số Học Thuật'), findsNothing);
      expect(find.text('Gợi Ý Sắp Xếp Nhanh Cho Nhà Bạn'), findsOneWidget);
      await _tap(tester, find.text('Chuyên sâu'));
      expect(_inCell('Ly', 'S8'), findsOneWidget);
      expect(_inCell('Ly', 'V3'), findsOneWidget);
      expect(_inCell('Ly', 'H8'), findsOneWidget);
      expect(_inCell('Ly', 'LN 5'), findsOneWidget);
      expect(_inCell('Ly', 'Ngũ Hoàng'), findsOneWidget);
      expect(_inCell('Đoài', 'Sinh Khí'), findsOneWidget);
      expect(_inCell('Ly', 'HƯỚNG'), findsOneWidget);
      expect(_inCell('Khảm', 'TỌA'), findsOneWidget);
      expect(_inDetail('Nam · Cung Ly — Hướng nhà'), findsOneWidget);
      expect(_inDetail('Lạc Thư #9 · Ngũ hành Hỏa'), findsOneWidget);
      expect(_inDetail('Sao 5 (Ngũ Hoàng (Liêm Trinh))'), findsOneWidget);
      expect(_inDetail('Tuyệt Mệnh'), findsOneWidget);
      expect(
        find.text('Thông Số Học Thuật & Thần Sát Năm 2026 (Bính Ngọ)'),
        findsOneWidget,
      );
      expect(find.textContaining('Sơn bàn: Sao 4 nhập trung'), findsOneWidget);
      expect(
        find.textContaining('Tam Sát: Bắc (Hợi, Tý, Sửu)'),
        findsOneWidget,
      );
      expect(find.text('Khuyến Nghị Phối Hợp Không Gian'), findsOneWidget);
      expect(find.text('GIA CHỦ & MỆNH LÝ'), findsOneWidget);
      expect(find.text('Tọa Tý · Hướng Ngọ'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('khách chưa có ngày sinh: chạm ô tóm tắt để nhập', (
      tester,
    ) async {
      await _pump(tester, fixture: 'analyze_no_birth');
      expect(find.text('Chưa nhập ngày sinh'), findsOneWidget);
      expect(find.text('Hợp tuổi bạn'), findsNothing);
      expect(find.text('Ưu tiên góc khác'), findsNothing);
      expect(_inDetail('Độ hợp tuổi:'), findsNothing);
      await _tap(tester, find.text('Chạm để nhập ngày sinh'));
      await tester.pumpAndSettle();
      expect(find.text('Thông tin nhà'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('đang tính lần đầu thì báo đang lập, chưa vẽ lưới', (
      tester,
    ) async {
      final gate = newGate();
      await _pump(tester, setup: (r) => r.gate = gate);
      expect(find.text('Đang lập tinh bàn…'), findsOneWidget);
      expect(_cell('Ly'), findsNothing);
      gate.complete();
      await tester.pump();
      await tester.pump();
      expect(_cell('Ly'), findsOneWidget);
      expect(find.text('Đang lập tinh bàn…'), findsNothing);
      await _unmount(tester);
    });

    testWidgets('lỗi mạng: báo lỗi, Thử lại thì hiện bản đồ', (tester) async {
      await _pump(tester, setup: (r) => r.failures = 1);
      expect(_cell('Ly'), findsNothing);
      await _tap(tester, find.text('Thử lại'));
      await tester.pump();
      expect(_cell('Ly'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('nút cuối sang phần đo từng phòng', (tester) async {
      await _pump(tester);
      await _tap(tester, find.text('Đo La Bàn Từng Phòng Riêng →'));
      expect(find.text('Đo Từng Phòng'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('ô đọc được bằng trình đọc màn hình', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester);
      expect(
        find.bySemanticsLabel(RegExp('^Nam, Mặt tiền, Nên giữ yên tĩnh')),
        findsOneWidget,
      );
      await _unmount(tester);
      handle.dispose();
    });

    for (final width in [288.0, 360.0, 412.0]) {
      for (final scale in [1.0, 1.6]) {
        testWidgets('không tràn ở ${width.toInt()}px, chữ $scale×', (
          tester,
        ) async {
          await _pump(
            tester,
            size: Size(width, 4200),
            scale: scale,
            fixture: 'analyze_female_van9',
          );
          expect(tester.takeException(), isNull);
          await _tap(tester, find.text('Chuyên sâu'));
          await _tap(tester, find.text('Nam trên'));
          expect(tester.takeException(), isNull);
          await _unmount(tester);
        });
      }
    }
  });
}
