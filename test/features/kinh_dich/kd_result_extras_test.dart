import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_result_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/result/kd_board_grid.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/result/kd_result_body.dart';

import 'kd_cast_flow_fakes.dart' show expectAccessible;
import 'kd_fixtures.dart';

class _Auth extends AuthController {
  @override
  Future<AuthSession?> build() async => null;
}

late ProviderContainer _container;

Future<void> _pump(
  WidgetTester tester, {
  String fixture = 'cast_one_moving',
  Size size = const Size(390, 900),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _container = ProviderContainer(
    overrides: [authControllerProvider.overrideWith(_Auth.new)],
  );
  addTearDown(_container.dispose);
  _container
      .read(kdResultProvider.notifier)
      .open(KdCast.fromBody(kdFixture(fixture)), question: 'Có nên nhận việc?');
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: _container,
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: const MaterialApp(home: Scaffold(body: KdResultBody())),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  // Danh sách dựng lười: khối chưa dựng thì cuộn tới trước.
  if (f.evaluate().isEmpty) await _scrollTo(tester, f);
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump(const Duration(milliseconds: 400));
}

/// Danh sách dựng lười: cuộn tới khi khối cần xem được dựng.
Future<void> _scrollTo(WidgetTester tester, Finder f) =>
    tester.scrollUntilVisible(
      f,
      300,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  group('đầu lá quẻ: Bản · Hỗ · Biến', () {
    testWidgets('quẻ có hào động: đủ ba quẻ, câu tượng, họ (cung)', (
      tester,
    ) async {
      await _pump(tester);
      expect(find.textContaining('CHỦ #'), findsOneWidget);
      expect(find.textContaining('HỖ #'), findsOneWidget);
      expect(find.textContaining('BIẾN #'), findsOneWidget);
      // Mỗi quẻ một thẻ: nhãn kèm số quẻ, tên và họ (cung).
      expect(find.text('CHỦ #14'), findsOneWidget);
      expect(find.text('HỖ #43'), findsOneWidget);
      expect(find.text('BIẾN #38'), findsOneWidget);
      expect(find.textContaining('Họ Càn'), findsWidgets);
      expect(find.textContaining('Hào 3 động'), findsOneWidget);
      expect(find.textContaining('Không Vong: Thân - Dậu'), findsOneWidget);
      expect(find.text('3 Đồng Xu · 09:30 01/03'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('ba thẻ quẻ cùng hàng, dòng "Họ" sát đáy thẳng nhau', (
      tester,
    ) async {
      await _pump(tester);
      final homes = find.textContaining('Họ ');
      expect(homes, findsNWidgets(3));
      final bottoms = [
        for (var i = 0; i < 3; i++) tester.getRect(homes.at(i)).bottom,
      ];
      expect(bottoms[1], closeTo(bottoms[0], 0.5));
      expect(bottoms[2], closeTo(bottoms[0], 0.5));
      final tops = [
        for (final l in ['CHỦ #14', 'HỖ #43', 'BIẾN #38'])
          tester.getRect(find.text(l)).top,
      ];
      expect(tops[1], closeTo(tops[0], 0.5));
      expect(tops[2], closeTo(tops[0], 0.5));
      await _unmount(tester);
    });

    testWidgets('màn hẹp, chữ lớn: ba quẻ xếp dọc, mỗi quẻ một hàng', (
      tester,
    ) async {
      await _pump(tester, size: const Size(288, 900), textScale: 1.6);
      final tops = [
        for (final l in ['CHỦ #14', 'HỖ #43', 'BIẾN #38'])
          tester.getRect(find.text(l)).top,
      ];
      expect(tops[1], greaterThan(tops[0]));
      expect(tops[2], greaterThan(tops[1]));
      expect(tester.takeException(), isNull);
      await _unmount(tester);
    });

    testWidgets('quẻ tĩnh: Bản (tĩnh) và Hỗ, không có quẻ Biến', (
      tester,
    ) async {
      await _pump(tester, fixture: 'cast_static');
      expect(find.textContaining('TĨNH #'), findsOneWidget);
      expect(find.textContaining('HỖ #'), findsOneWidget);
      expect(find.textContaining('BIẾN #'), findsNothing);
      expect(
        find.textContaining('Quẻ tĩnh, không hào nào động'),
        findsOneWidget,
      );
      await _unmount(tester);
    });

    testWidgets(
      '"Chi tiết lập quẻ" gập sẵn; mở ra đủ thông tin, giữ khi đổi tab',
      (tester) async {
        await _pump(tester);
        expect(find.text('THỜI ĐIỂM LẬP QUẺ'), findsNothing);
        await _tap(tester, find.text('Chi tiết lập quẻ'));
        expect(find.text('THỜI ĐIỂM LẬP QUẺ'), findsOneWidget);
        expect(find.text('09:30 · 01/03/2026 (UTC+7)'), findsOneWidget);
        expect(find.text('TỨ TRỤ'), findsOneWidget);
        expect(find.text('Giáp Tuất'), findsOneWidget);
        expect(find.text('Vũ Thủy'), findsOneWidget);
        expect(find.text('Tuất (Thổ)'), findsOneWidget);
        expect(find.text('Dần (Mộc)'), findsOneWidget);
        expect(find.text('Tuần Không: Thân, Dậu'), findsOneWidget);
        expect(find.text('Nguyệt Phá: Thân'), findsOneWidget);
        expect(find.text('Nhật Xung: Thìn'), findsOneWidget);

        await _tap(tester, find.text('Lục Hào'));
        expect(find.text('THỜI ĐIỂM LẬP QUẺ'), findsOneWidget);

        // Gập lại được.
        await _tap(tester, find.text('Chi tiết lập quẻ'));
        expect(find.text('THỜI ĐIỂM LẬP QUẺ'), findsNothing);
        await _unmount(tester);
      },
    );

    testWidgets('mở lá quẻ khác thì khối chi tiết gập lại', (tester) async {
      await _pump(tester);
      await _tap(tester, find.text('Chi tiết lập quẻ'));
      expect(find.text('TỨ TRỤ'), findsOneWidget);
      _container
          .read(kdResultProvider.notifier)
          .open(KdCast.fromBody(kdFixture('cast_static')));
      await tester.pump();
      await tester.pump();
      expect(find.text('TỨ TRỤ'), findsNothing);
      await _unmount(tester);
    });

    testWidgets('"Các từ này nghĩa là gì?" mở bảng giải nghĩa', (tester) async {
      await _pump(tester);
      await _tap(tester, find.text('Chi tiết lập quẻ'));
      await _tap(tester, find.text('Các từ này nghĩa là gì?'));
      expect(find.text('Các từ trong lá quẻ'), findsOneWidget);
      expect(find.text('Tuần Không'), findsOneWidget);
      expect(find.text('Nguyệt Phá'), findsOneWidget);
      await _unmount(tester);
    });
  });

  group('tab Lục Hào: Quẻ chủ | Quẻ biến', () {
    testWidgets('mặc định quẻ chủ; chuyển sang quẻ biến rồi về lại', (
      tester,
    ) async {
      await _pump(tester);
      await _tap(tester, find.text('Lục Hào'));
      expect(find.text('Quẻ chủ'), findsOneWidget);
      expect(find.text('Quẻ biến'), findsOneWidget);
      expect(find.textContaining('Quẻ chủ · '), findsOneWidget);
      expect(find.textContaining('Chạm vào một hào'), findsOneWidget);
      // Quẻ hỗ không nằm ở tab này.
      expect(find.text('Quẻ hỗ'), findsNothing);

      await _tap(tester, find.text('Quẻ biến'));
      expect(find.textContaining('Quẻ biến · '), findsOneWidget);
      expect(
        find.textContaining('Lục Thân tính theo cung quẻ chủ (Càn · Kim)'),
        findsOneWidget,
      );
      expect(find.textContaining('Chạm vào một hào'), findsNothing);
      // Chỉ còn mũi tên của nút Trường Sinh; các hàng hào không chạm được.
      expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
      expect(find.text('H6'), findsOneWidget);

      await _tap(tester, find.text('Quẻ chủ'));
      expect(find.textContaining('Chạm vào một hào'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets(
      'chọn quẻ biến được nhớ khi đổi tab, về chủ khi mở lá quẻ khác',
      (tester) async {
        await _pump(tester);
        await _tap(tester, find.text('Lục Hào'));
        await _tap(tester, find.text('Quẻ biến'));
        await _tap(tester, find.text('Lời quẻ'));
        await _tap(tester, find.text('Lục Hào'));
        expect(find.textContaining('Quẻ biến · '), findsOneWidget);
        _container
            .read(kdResultProvider.notifier)
            .open(KdCast.fromBody(kdFixture('cast_all_moving')));
        await tester.pump();
        await tester.pump();
        await _tap(tester, find.text('Lục Hào'));
        expect(find.textContaining('Quẻ chủ · '), findsOneWidget);
        await _unmount(tester);
      },
    );

    testWidgets('hàng hào động có nhãn quan hệ hào biến ở cả hai bảng', (
      tester,
    ) async {
      await _pump(tester);
      await _tap(tester, find.text('Lục Hào'));
      expect(find.text('Hóa Thoái Thần'), findsOneWidget);
      await _tap(tester, find.text('Quẻ biến'));
      expect(find.text('Hóa Thoái Thần'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('quẻ tĩnh: không có công tắc, chỉ bảng quẻ chủ', (
      tester,
    ) async {
      await _pump(tester, fixture: 'cast_static');
      await _tap(tester, find.text('Lục Hào'));
      expect(find.text('Quẻ chủ'), findsNothing);
      expect(find.text('Quẻ biến'), findsNothing);
      expect(find.textContaining('Chạm vào một hào'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets(
      'bảng "Trường Sinh & Thần Sát": đủ 6 hào, mỗi hào có Chủ/Hỗ/Biến',
      (tester) async {
        await _pump(tester);
        await _tap(tester, find.text('Lục Hào'));
        await _tap(tester, find.text('Trường Sinh & Thần Sát của 6 hào'));
        expect(find.text('Trường Sinh & Thần Sát'), findsOneWidget);
        expect(find.text('Hào Thượng'), findsOneWidget);
        expect(find.text('Chủ'), findsWidgets);
        expect(find.text('Hỗ'), findsWidgets);
        expect(find.text('Biến'), findsWidgets);
        expect(find.textContaining('Trường Sinh: ngày'), findsWidgets);
        await _unmount(tester);
      },
    );

    testWidgets('quẻ tĩnh: bảng Trường Sinh chỉ có Chủ và Hỗ', (tester) async {
      await _pump(tester, fixture: 'cast_static');
      await _tap(tester, find.text('Lục Hào'));
      await _tap(tester, find.text('Trường Sinh & Thần Sát của 6 hào'));
      expect(find.text('Chủ'), findsWidgets);
      expect(find.text('Biến'), findsNothing);
      await _unmount(tester);
    });
  });

  group('tab Lời quẻ: thẻ quẻ Hỗ', () {
    testWidgets('có tiêu đề, tên quẻ Hỗ, quái từ; mở được bảng Nạp Giáp', (
      tester,
    ) async {
      await _pump(tester);
      await _scrollTo(tester, find.text('QUẺ HỖ · DIỄN BIẾN ẨN'));
      expect(find.text('QUẺ HỖ · DIỄN BIẾN ẨN'), findsOneWidget);
      final link = find.text('Xem bảng Nạp Giáp của quẻ Hỗ');
      await _tap(tester, link);
      expect(find.text('Nạp Giáp · Trạch Thiên Quải'), findsOneWidget);
      expect(find.textContaining('theo cung của chính quẻ Hỗ'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(KdBoardGrid),
          matching: find.byIcon(Icons.chevron_right_rounded),
        ),
        findsNothing,
      );
      await _unmount(tester);
    });
  });

  group('không tràn, đạt chuẩn trợ năng', () {
    for (final c in [(288.0, 1.6), (320.0, 1.3), (412.0, 1.0)]) {
      testWidgets('cả 3 tab + các bảng ở ${c.$1.toInt()}px, chữ ${c.$2}×', (
        tester,
      ) async {
        await _pump(tester, size: Size(c.$1, 800), textScale: c.$2);
        for (final tab in ['Lời quẻ', 'Lục Hào']) {
          await _tap(tester, find.text(tab));
          expect(tester.takeException(), isNull, reason: tab);
        }
        await _tap(tester, find.text('Chi tiết lập quẻ'));
        expect(tester.takeException(), isNull);
        await _tap(tester, find.text('Quẻ biến'));
        expect(tester.takeException(), isNull);
        await _tap(tester, find.text('Trường Sinh & Thần Sát của 6 hào'));
        expect(tester.takeException(), isNull);
        await _unmount(tester);
      });
    }

    testWidgets('trợ năng: đầu lá quẻ đã mở và tab Lục Hào quẻ biến', (
      tester,
    ) async {
      await _pump(tester);
      await _tap(tester, find.text('Chi tiết lập quẻ'));
      await expectAccessible(tester);
      await _tap(tester, find.text('Lục Hào'));
      await _tap(tester, find.text('Quẻ biến'));
      await expectAccessible(tester);
      await _unmount(tester);
    });
  });
}
