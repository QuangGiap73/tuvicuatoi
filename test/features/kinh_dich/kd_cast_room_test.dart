import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/core/widgets/heritage/heritage_caps_button.dart';
import 'package:tuvicuatoi/features/ai_chat/presentation/state/ai_chat_launcher_suppression.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kinh_dich_repository.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast_request.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_error.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/pages/kd_hub_page.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/pages/kd_result_page.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_cast_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/cast/kd_yarrow_stage.dart';

import 'kd_cast_flow_fakes.dart';

class _Auth extends AuthController {
  @override
  Future<AuthSession?> build() async => null;
}

late FakeKdRepo _repo;
late ProviderContainer _container;

Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 900),
  double textScale = 1,
  bool reduceMotion = false,
  List<bool> faces = const [true, false, false], // Dương Âm Âm = 7
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _repo = FakeKdRepo();
  final router = GoRouter(
    initialLocation: AppRoute.kinhDich,
    routes: [
      GoRoute(
        path: AppRoute.kinhDich,
        builder: (_, _) => const KdHubPage(),
        routes: [
          GoRoute(path: 'result', builder: (_, _) => const KdResultPage()),
        ],
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(_Auth.new),
        kinhDichRepositoryProvider.overrideWithValue(_repo),
        kdRandomProvider.overrideWithValue(ScriptedRandom(faces)),
        kdClockProvider.overrideWithValue(() => DateTime(2026, 3, 1, 9, 30)),
      ],
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
        ),
        child: MaterialApp.router(routerConfig: router),
      ),
    ),
  );
  _container = ProviderScope.containerOf(
    tester.element(find.byType(KdHubPage)),
  );
  await tester.pump();
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _toss(WidgetTester tester) async {
  final btn = find.textContaining('Tung 3 đồng xu');
  await tester.ensureVisible(btn);
  await tester.pump();
  await tester.tap(btn);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1200));
}

void main() {
  testWidgets('phòng gieo: câu hỏi, 3 cách gieo, đồng xu, bảng 6 hào', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Phòng Gieo Quẻ'), findsOneWidget);
    expect(find.text('NIỆM SỰ CẦN HỎI'), findsOneWidget);
    expect(find.text('0/500'), findsOneWidget);
    expect(find.textContaining('Giờ '), findsOneWidget);
    for (final m in ['3 Đồng Xu', 'Mai Hoa', 'Cỏ Thi']) {
      expect(find.text(m), findsOneWidget);
    }
    expect(find.text('Tung 3 đồng xu · Hào 1'), findsOneWidget);
    expect(find.text('Đã lập 0/6 hào'), findsOneWidget);
    expect(find.text('Gieo nhanh 6 hào'), findsOneWidget);
    for (var i = 1; i <= 6; i++) {
      expect(find.text('H$i'), findsOneWidget);
    }
    // Chưa tung thì chưa có kết quả nào hiện ra.
    expect(find.text('Dương · 陽'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('tung một lần: xoay rồi ghi hào 1, hiện mặt đồng xu', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Tung 3 đồng xu · Hào 1'));
    await tester.pump();
    expect(find.text('Đồng xu đang xoay…'), findsOneWidget);
    expect(find.text('Đã lập 0/6 hào'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.text('Đã lập 1/6 hào'), findsOneWidget);
    expect(find.text('Tung 3 đồng xu · Hào 2'), findsOneWidget);
    // Kịch bản Dương, Âm, Âm.
    expect(find.text('Dương · 陽'), findsOneWidget);
    expect(find.text('Âm · 陰'), findsNWidgets(2));
    expect(_container.read(kdCastProvider).lines, [7]);
    await _unmount(tester);
  });

  testWidgets('bấm liên tục lúc đồng xu đang xoay chỉ ghi một hào', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Tung 3 đồng xu · Hào 1'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Đồng xu đang xoay…'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 1200));
    expect(_container.read(kdCastProvider).lines, hasLength(1));
    await _unmount(tester);
  });

  testWidgets('chế độ giảm chuyển động: ghi hào ngay, không xoay', (
    tester,
  ) async {
    await _pump(tester, reduceMotion: true);
    await tester.tap(find.text('Tung 3 đồng xu · Hào 1'));
    await tester.pump();
    expect(find.text('Đã lập 1/6 hào'), findsOneWidget);
    expect(find.text('Đồng xu đang xoay…'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('tung đủ 6 lần rồi lập quẻ: mở lá quẻ thật, rồi gieo mới', (
    tester,
  ) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField), 'Có nên nhận việc mới?');
    for (var i = 0; i < 6; i++) {
      await _toss(tester);
    }
    expect(find.text('Đã lập 6/6 hào'), findsOneWidget);
    expect(find.text('Lập Lá Quẻ'), findsOneWidget);
    expect(find.text('Gieo lại từ đầu'), findsOneWidget);
    expect(find.text('Gieo nhanh 6 hào'), findsNothing);

    await tester.tap(find.text('Lập Lá Quẻ'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(_repo.castRequests.single.lines, List.filled(6, 7));
    expect(find.text('Lá Quẻ & Luận Giải'), findsOneWidget);
    expect(find.text('Hỏa Thiên Đại Hữu'), findsOneWidget);
    expect(find.text('Hỏa Trạch Khuê'), findsOneWidget);
    expect(find.text('QUẺ BẢN'), findsOneWidget);
    expect(find.text('QUẺ BIẾN'), findsOneWidget);
    expect(find.text('“Có nên nhận việc mới?”'), findsOneWidget);
    expect(find.textContaining('Không Vong: Thân - Dậu'), findsOneWidget);

    await tester.ensureVisible(find.text('Gieo Quẻ Mới'));
    await tester.tap(find.text('Gieo Quẻ Mới'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Phòng Gieo Quẻ'), findsOneWidget);
    expect(find.text('Đã lập 0/6 hào'), findsOneWidget);
    expect(find.text('0/500'), findsOneWidget, reason: 'câu hỏi cũ đã xóa');
    await _unmount(tester);
  });

  testWidgets('gieo nhanh rồi gieo lại từ đầu', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Gieo nhanh 6 hào'));
    await tester.pump();
    expect(find.text('Đã lập 6/6 hào'), findsOneWidget);
    await tester.tap(find.text('Gieo lại từ đầu'));
    await tester.pump();
    expect(find.text('Đã lập 0/6 hào'), findsOneWidget);
    expect(find.text('Tung 3 đồng xu · Hào 1'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('lỗi mạng khi lập quẻ: báo lỗi, giữ 6 hào, bấm thử lại', (
    tester,
  ) async {
    await _pump(tester);
    _repo.castError = KdException.of(KdErrorKind.offline);
    await tester.tap(find.text('Gieo nhanh 6 hào'));
    await tester.pump();
    await tester.tap(find.text('Lập Lá Quẻ'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
    expect(find.text('Thử lập lại'), findsOneWidget);
    expect(find.text('Đã lập 6/6 hào'), findsOneWidget);
    expect(find.text('Lá Quẻ & Luận Giải'), findsNothing);

    _repo.castError = null;
    await tester.tap(find.text('Thử lập lại'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Lá Quẻ & Luận Giải'), findsOneWidget);
    await _unmount(tester);
  });

  group('Mai Hoa', () {
    testWidgets('theo giờ: hiện giờ âm lịch, không có bảng hào, lập quẻ ngay', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.text('Mai Hoa'));
      await tester.pump();
      expect(find.text('MAI HOA DỊCH SỐ'), findsOneWidget);
      expect(find.text('Giờ Tỵ'), findsOneWidget);
      expect(find.textContaining('Năm Bính Ngọ'), findsOneWidget);
      expect(find.text('Đã lập 0/6 hào'), findsNothing);
      await tester.tap(find.text('Lập quẻ Mai Hoa'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(_repo.castRequests, hasLength(1));
      expect(_repo.castRequests.single.method, KdMethod.maiHoaTime);
      expect(find.text('Lá Quẻ & Luận Giải'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('theo số: nút chỉ chạy khi đủ hai số hợp lệ', (tester) async {
      await _pump(tester);
      await tester.tap(find.text('Mai Hoa'));
      await tester.pump();
      await tester.tap(find.text('Theo số'));
      await tester.pump();
      expect(find.text('Số thứ nhất'), findsOneWidget);
      expect(find.text('Số thứ hai'), findsOneWidget);
      expect(find.text('Số thứ ba (tùy chọn)'), findsOneWidget);

      Future<void> submit() async {
        await tester.tap(find.text('Lập quẻ Mai Hoa'), warnIfMissed: false);
        await tester.pump();
      }

      await submit();
      expect(_repo.castRequests, isEmpty, reason: 'chưa nhập số nào');

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(1), '18');
      await submit();
      expect(_repo.castRequests, isEmpty, reason: 'mới một số');

      await tester.enterText(fields.at(2), '2a6'); // chỉ nhận chữ số → 26
      await tester.enterText(fields.at(3), '5');
      await submit();
      await tester.pump(const Duration(milliseconds: 500));
      final r = _repo.castRequests.single;
      expect(r.method, KdMethod.maiHoaNumbers);
      expect([r.firstNumber, r.secondNumber, r.thirdNumber], [18, 26, 5]);
      await _unmount(tester);
    });

    testWidgets('đổi sang cách khác rồi quay lại: số đã nhập vẫn còn', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.text('Mai Hoa'));
      await tester.pump();
      await tester.tap(find.text('Theo số'));
      await tester.pump();
      await tester.enterText(find.byType(TextField).at(1), '18');
      await tester.tap(find.text('Cỏ Thi'));
      await tester.pump();
      await tester.tap(find.text('Mai Hoa'));
      await tester.pump();
      expect(find.text('18'), findsOneWidget);
      await _unmount(tester);
    });
  });

  group('Cỏ Thi', () {
    testWidgets('rút một hào: chia bó rồi ghi hào 9, giải thích phép tính', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.text('Cỏ Thi'));
      await tester.pump();
      expect(find.textContaining('ĐẠI DIỄN CỎ THI'), findsOneWidget);
      expect(find.text('Rút cỏ thi · Hào 1'), findsOneWidget);
      expect(find.text('Đã lập 0/6 hào'), findsOneWidget);

      await tester.tap(find.text('Rút cỏ thi · Hào 1'));
      await tester.pump();
      expect(find.text('Đang chia bó…'), findsOneWidget);
      // Nhịp 1 (chia bó) và nhịp 2 (rút que): chưa có hào nào.
      await tester.pump(const Duration(milliseconds: 1000));
      expect(_container.read(kdCastProvider).lines, isEmpty);
      // Nhịp 3: hào hiện to trên sân khấu, chưa vào bảng.
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('Lão Dương · hào động'), findsOneWidget);
      expect(_container.read(kdCastProvider).lines, isEmpty);
      await tester.pump(const Duration(milliseconds: 500));
      expect(_container.read(kdCastProvider).lines, hasLength(1));
      // Xong thì sân khấu trống lại, hào nằm trong bảng.
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Đã lập 1/6 hào'), findsOneWidget);
      expect(find.textContaining('÷ 4 ='), findsOneWidget);
      expect(find.text('Rút cỏ thi · Hào 2'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('gieo nhanh rồi lập lá quẻ bằng cỏ thi', (tester) async {
      await _pump(tester);
      await tester.tap(find.text('Cỏ Thi'));
      await tester.pump();
      await tester.tap(find.text('Gieo nhanh 6 hào'));
      await tester.pump();
      await tester.tap(find.text('Lập Lá Quẻ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final r = _repo.castRequests.single;
      expect(r.method, KdMethod.yarrowStalks);
      expect(r.lines, hasLength(6));
      expect(find.text('Lá Quẻ & Luận Giải'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('giảm chuyển động: ghi hào ngay, không chờ hiệu ứng', (
      tester,
    ) async {
      await _pump(tester, reduceMotion: true);
      await tester.tap(find.text('Cỏ Thi'));
      await tester.pump();
      await tester.tap(find.text('Rút cỏ thi · Hào 1'));
      await tester.pump();
      expect(_container.read(kdCastProvider).lines, hasLength(1));
      await _unmount(tester);
    });

    testWidgets('bấm liên tục lúc đang chia bó chỉ ghi một hào', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.text('Cỏ Thi'));
      await tester.pump();
      await tester.tap(find.text('Rút cỏ thi · Hào 1'));
      await tester.pump();
      await tester.tap(find.text('Đang chia bó…'), warnIfMissed: false);
      await tester.tap(find.text('Đang chia bó…'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 2100));
      expect(_container.read(kdCastProvider).lines, hasLength(1));
      await _unmount(tester);
    });

    testWidgets(
      'chạm sân khấu lúc đang chạy: bỏ qua hiệu ứng, ghi đúng một hào',
      (tester) async {
        await _pump(tester);
        await tester.tap(find.text('Cỏ Thi'));
        await tester.pump();
        await tester.tap(find.text('Rút cỏ thi · Hào 1'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(_container.read(kdCastProvider).lines, isEmpty);
        final stage = find.byType(KdYarrowStage);
        await tester.tap(stage);
        await tester.pump();
        expect(_container.read(kdCastProvider).lines, hasLength(1));
        // Chạm thêm khi đã xong không ghi thêm hào nào.
        await tester.tap(stage, warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 2200));
        expect(_container.read(kdCastProvider).lines, hasLength(1));
        expect(find.text('Rút cỏ thi · Hào 2'), findsOneWidget);
        await _unmount(tester);
      },
    );
  });

  testWidgets('đổi tab rồi quay lại vẫn giữ câu hỏi và các hào đã gieo', (
    tester,
  ) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField), 'Việc nhà');
    await _toss(tester);
    await tester.tap(find.text('64 Quẻ'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pump();
    expect(find.text('Việc nhà'), findsOneWidget);
    expect(find.text('Đã lập 1/6 hào'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('nút AI nổi bị ẩn ở phòng gieo, hiện lại ở tab khác', (
    tester,
  ) async {
    await _pump(tester);
    await tester.pump();
    expect(_container.read(aiChatLauncherSuppressionProvider), 1);
    await tester.tap(find.text('64 Quẻ'));
    await tester.pump();
    await tester.pump();
    expect(_container.read(aiChatLauncherSuppressionProvider), 0);
    await _unmount(tester);
  });

  for (final width in [288.0, 320.0, 412.0]) {
    testWidgets('không tràn ở ${width.toInt()}px, chữ lớn 1.6×', (
      tester,
    ) async {
      await _pump(tester, size: Size(width, 700), textScale: 1.6);
      await _toss(tester);
      await tester.tap(find.text('Gieo nhanh 6 hào'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await _unmount(tester);
    });
  }

  for (final width in [288.0, 320.0, 412.0]) {
    testWidgets('Mai Hoa và Cỏ Thi không tràn ở ${width.toInt()}px, chữ 1.6×', (
      tester,
    ) async {
      await _pump(tester, size: Size(width, 700), textScale: 1.6);
      Future<void> tap(String label) async {
        final f = find.text(label);
        await tester.ensureVisible(f);
        await tester.pump();
        await tester.tap(f);
        await tester.pump();
      }

      for (final label in ['Mai Hoa', 'Cỏ Thi', '3 Đồng Xu']) {
        await tap(label);
        expect(tester.takeException(), isNull, reason: label);
      }
      await tap('Mai Hoa');
      await tap('Theo số');
      expect(tester.takeException(), isNull, reason: 'theo số');
      await tap('Cỏ Thi');
      await tap('Rút cỏ thi · Hào 1');
      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.takeException(), isNull, reason: 'cỏ thi đang chia');
      await tester.pump(const Duration(milliseconds: 1500));
      await _unmount(tester);
    });
  }

  for (final w in [320.0, 360.0, 390.0, 412.0, 432.0]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('hàng nút tab cân hai bên ở ${w.toInt()}px, chữ $scale×', (
        tester,
      ) async {
        await _pump(tester, size: Size(w, 900), textScale: scale);
        final pills = find.byType(HeritageCapsButton);
        // Gom các nút theo hàng (cùng tọa độ y); mỗi hàng phải cân hai bên và
        // các nút cùng hàng phải rộng bằng nhau.
        final rows = <double, List<Rect>>{};
        for (var i = 0; i < pills.evaluate().length; i++) {
          final button = tester.widget<HeritageCapsButton>(pills.at(i));
          if (button.size != HeritageCapsSize.pill) continue;
          final r = tester.getRect(pills.at(i));
          rows.putIfAbsent(r.top.roundToDouble(), () => []).add(r);
        }
        expect(rows, isNotEmpty);
        for (final row in rows.values) {
          row.sort((a, b) => a.left.compareTo(b.left));
          expect(
            row.first.left,
            moreOrLessEquals(w - row.last.right, epsilon: 1),
            reason: 'lệch trái/phải ở ${w.toInt()}px',
          );
          for (final r in row) {
            expect(r.width, moreOrLessEquals(row.first.width, epsilon: 1));
          }
        }
        await _unmount(tester);
      });
    }
  }

  testWidgets('bảng 6 hào đọc được bằng trình đọc màn hình', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, faces: [true, true, true]); // 9: dương, hào động
    await _toss(tester);
    expect(find.bySemanticsLabel('Hào 1: dương, hào động'), findsOneWidget);
    expect(find.bySemanticsLabel('Hào 2: chưa gieo'), findsOneWidget);
    handle.dispose();
    await _unmount(tester);
  });
}
