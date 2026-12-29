import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kinh_dich_repository.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_error.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_interpretation.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/pages/kd_hub_page.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/pages/kd_result_page.dart';
import 'package:tuvicuatoi/features/kinh_dich/state/kd_hub_state.dart';

import 'kd_cast_flow_fakes.dart';

const _user = AuthUser(
  id: 'u1',
  email: 'a@example.com',
  fullName: 'Người thử',
  coinBalance: 1000,
  isPremium: false,
  role: 'member',
  authProvider: 'credentials',
);

class _Auth extends AuthController {
  _Auth(this.user);
  final AuthUser? user;

  @override
  Future<AuthSession?> build() async =>
      user == null ? null : AuthSession(token: 't', user: user!);
}

late FakeKdRepo _repo;
late GoRouter _router;

Future<void> _pump(
  WidgetTester tester, {
  AuthUser? user = _user,
  void Function(FakeKdRepo repo)? setup,
  Size size = const Size(390, 900),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _repo = FakeKdRepo();
  setup?.call(_repo);
  _router = GoRouter(
    initialLocation: AppRoute.kinhDich,
    routes: [
      GoRoute(
        path: AppRoute.kinhDich,
        builder: (_, _) => const KdHubPage(initialTab: KdHubTab.journal),
        routes: [
          GoRoute(path: 'result', builder: (_, _) => const KdResultPage()),
        ],
      ),
      GoRoute(
        path: AppRoute.login,
        builder: (_, _) => const Scaffold(body: Text('TRANG ĐĂNG NHẬP')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => _Auth(user)),
        kinhDichRepositoryProvider.overrideWithValue(_repo),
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
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 200));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 200));
  await tester.tap(finder.first);
  await _settle(tester);
}

void _seed(FakeKdRepo repo) {
  final a = fakeReading(
    'r1',
    question: 'Có nên nhận việc mới?',
    interpreted: true,
    domain: KdDomain.congDanh,
  );
  final b = fakeReading(
    'r2',
    question: 'Mua nhà năm nay được không?',
    ben: 'Địa Thiên Thái',
    bian: '',
    lines: const [7, 7, 7, 8, 8, 8],
    domain: KdDomain.taiLoc,
  );
  repo.journal.addAll([a, b]);
  repo.readingDetails['r1'] = fakeReadingDetail(
    a,
    interpretation: '## Tổng quan\nBài luận **đã lưu** từ trước.',
  );
  repo.readingDetails['r2'] = fakeReadingDetail(b);
}

void main() {
  group('trạng thái', () {
    testWidgets('khách được mời đăng nhập, không gọi máy chủ', (tester) async {
      await _pump(tester, user: null);
      expect(find.text('Đăng nhập để xem sổ quẻ'), findsOneWidget);
      expect(_repo.readingsCalls, isEmpty);
      await _unmount(tester);
    });

    testWidgets('sổ trống: mời gieo quẻ và chuyển sang tab Gieo Quẻ', (
      tester,
    ) async {
      await _pump(tester);
      expect(find.text('Sổ quẻ còn trống'), findsOneWidget);
      expect(find.byType(TextField), findsNothing, reason: 'chưa có gì để tìm');
      await _tap(tester, find.text('Gieo quẻ'));
      expect(find.text('NIỆM SỰ CẦN HỎI'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('lỗi tải: báo lỗi và thử lại được', (tester) async {
      await _pump(
        tester,
        setup: (r) {
          _seed(r);
          r.readingsError = KdException.of(KdErrorKind.offline);
        },
      );
      expect(find.text('Chưa tải được sổ quẻ'), findsOneWidget);
      expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
      _repo.readingsError = null;
      await _tap(tester, find.text('Thử lại'));
      expect(find.text('Có nên nhận việc mới?'), findsOneWidget);
      await _unmount(tester);
    });
  });

  group('danh sách', () {
    testWidgets('thẻ quẻ: ngày, tên Bản → Biến, câu hỏi, huy hiệu, cách gieo', (
      tester,
    ) async {
      await _pump(tester, setup: _seed);
      expect(find.text('2 quẻ đã lưu'), findsOneWidget);
      expect(find.text('Hỏa Thiên Đại Hữu → Hỏa Trạch Khuê'), findsOneWidget);
      expect(
        find.text('Địa Thiên Thái'),
        findsOneWidget,
        reason: 'quẻ tĩnh chỉ một tên',
      );
      expect(find.text('Có nên nhận việc mới?'), findsOneWidget);
      expect(find.text('14/03 ÂL · 01/05/2026'), findsNWidgets(2));
      expect(find.text('Đã luận giải'), findsOneWidget, reason: 'chỉ quẻ r1');
      expect(find.textContaining('3 Đồng Xu · Công danh'), findsOneWidget);
      expect(find.text('Xem lá quẻ ›'), findsNWidgets(2));
      await _unmount(tester);
    });

    testWidgets('chip lĩnh vực kèm số quẻ; chọn thì lọc ở máy chủ', (
      tester,
    ) async {
      await _pump(tester, setup: _seed);
      expect(find.text('Công danh & Sự nghiệp · 1'), findsOneWidget);
      await tester.drag(
        find.text('Công danh & Sự nghiệp · 1'),
        const Offset(-250, 0),
      );
      await tester.pump();
      expect(find.text('Tài lộc · 1'), findsOneWidget);
      await _tap(tester, find.text('Tài lộc · 1'));
      expect(_repo.readingsCalls.last.domain, 'tai_loc');
      expect(find.text('Mua nhà năm nay được không?'), findsOneWidget);
      expect(find.text('Có nên nhận việc mới?'), findsNothing);
      expect(find.text('1 quẻ khớp · 2 quẻ đã lưu'), findsOneWidget);
      await tester.drag(find.text('Tài lộc · 1'), const Offset(400, 0));
      await tester.pump();
      await _tap(tester, find.text('Tất cả'));
      expect(find.text('Có nên nhận việc mới?'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('tìm kiếm chờ ngừng gõ rồi mới gọi; không khớp thì báo', (
      tester,
    ) async {
      await _pump(tester, setup: _seed);
      final before = _repo.readingsCalls.length;
      await tester.enterText(find.byType(TextField), 'mua nhà');
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        _repo.readingsCalls,
        hasLength(before),
        reason: 'đang gõ, chưa gọi',
      );
      await tester.pump(const Duration(milliseconds: 500));
      await _settle(tester);
      expect(_repo.readingsCalls.last.query, 'mua nhà');
      expect(find.text('Mua nhà năm nay được không?'), findsOneWidget);
      expect(find.text('Có nên nhận việc mới?'), findsNothing);

      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pump(const Duration(milliseconds: 600));
      await _settle(tester);
      expect(find.text('Không tìm thấy'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('cuộn xuống cuối thì tải trang kế tiếp', (tester) async {
      await _pump(
        tester,
        setup: (r) {
          for (var i = 1; i <= 45; i++) {
            r.journal.add(fakeReading('q$i', question: 'Câu hỏi thứ $i?'));
          }
        },
      );
      expect(find.text('45 quẻ đã lưu'), findsOneWidget);
      expect(_repo.readingsCalls.where((c) => c.page == 2), isEmpty);
      for (var i = 0; i < 12; i++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
        await _settle(tester);
      }
      expect(_repo.readingsCalls.where((c) => c.page == 2), hasLength(1));
      expect(_repo.readingsCalls.where((c) => c.page == 3), hasLength(1));
      expect(find.text('Câu hỏi thứ 45?'), findsOneWidget);
      await _unmount(tester);
    });
  });

  group('xem lại một lá quẻ', () {
    testWidgets('mở lá quẻ có bài luận: hiện sẵn, đã lưu, không gọi trả phí', (
      tester,
    ) async {
      await _pump(tester, setup: _seed);
      await _tap(tester, find.text('Có nên nhận việc mới?'));
      expect(_repo.openedIds, ['r1']);
      expect(find.text('Lá Quẻ & Luận Giải'), findsOneWidget);
      // Có bài luận sẵn: vào thẳng tab Luận giải AI và tab có chấm báo.
      // Đầu lá quẻ cao hơn một màn nhỏ nên cuộn nhẹ để thẻ luận giải được dựng.
      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, -400),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('LUẬN GIẢI CHUYÊN SÂU'), findsOneWidget);
      final semantics = tester.ensureSemantics();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Luận giải')).hint,
        'Đã có bài luận giải',
      );
      semantics.dispose();
      expect(find.text('“Có nên nhận việc mới?”'), findsWidgets);
      expect(find.textContaining('đã lưu'), findsWidgets);
      expect(find.text('Đã lưu'), findsOneWidget);
      expect(_repo.interpretRequests, isEmpty);
      expect(_repo.purchaseCalls, 0);
      expect(_repo.saveRequests, isEmpty);

      // Thoát không bị chặn vì bài luận đã nằm trong sổ.
      await _tap(tester, find.text('Gieo Quẻ Mới'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.text('Bài luận giải chưa được lưu'), findsNothing);
      expect(find.text('Có nên nhận việc mới?'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets(
      'mở lá quẻ chưa luận giải 3 đồng xu: luận giải được, vẫn một id',
      (tester) async {
        await _pump(tester, setup: _seed, size: const Size(390, 4000));
        await _tap(tester, find.text('Mua nhà năm nay được không?'));
        expect(find.text('Đã lưu'), findsOneWidget);
        await _tap(tester, find.text('Luận giải')); // mở ở tab Lời quẻ
        expect(find.text('Luận giải · 250 Xu'), findsOneWidget);
        await _tap(tester, find.text('Luận giải · 250 Xu'));
        await tester.tap(find.text('Luận giải · 250 Xu').last);
        await _settle(tester);
        await _settle(tester);
        expect(_repo.interpretRequests, hasLength(1));
        expect(
          _repo.interpretRequests.single.question,
          'Mua nhà năm nay được không?',
        );
        expect(find.text('Cập nhật Sổ Quẻ'), findsOneWidget);
        await _tap(tester, find.text('Cập nhật Sổ Quẻ'));
        expect(
          _repo.saveRequests.single.id,
          'r2',
          reason: 'cập nhật đúng lá quẻ cũ',
        );
        await _unmount(tester);
      },
    );

    testWidgets('bấm đúp: chỉ tải chi tiết một lần', (tester) async {
      await _pump(tester, setup: _seed);
      final gate = Completer<void>();
      _repo.openGate = gate.future;
      final card = find.text('Có nên nhận việc mới?');
      await tester.tap(card);
      await tester.pump();
      await tester.tap(find.text('Mua nhà năm nay được không?'));
      await tester.pump();
      gate.complete();
      await _settle(tester);
      expect(_repo.openedIds, ['r1']);
      await _unmount(tester);
    });

    testWidgets('lỗi tải chi tiết: báo lỗi, ở lại danh sách', (tester) async {
      await _pump(tester, setup: _seed);
      _repo.openError = KdException.of(KdErrorKind.offline);
      await _tap(tester, find.text('Có nên nhận việc mới?'));
      expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
      expect(find.text('Lá Quẻ & Luận Giải'), findsNothing);
      // Bấm lại được sau khi lỗi.
      _repo.openError = null;
      await tester.pump(const Duration(seconds: 5));
      await _tap(tester, find.text('Có nên nhận việc mới?'));
      expect(find.text('Lá Quẻ & Luận Giải'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('lá quẻ đã bị xóa nơi khác: báo và làm mới danh sách', (
      tester,
    ) async {
      await _pump(tester, setup: _seed);
      _repo.readingDetails.remove('r1');
      _repo.journal.removeWhere((r) => r.id == 'r1');
      await _tap(tester, find.text('Có nên nhận việc mới?'));
      expect(find.textContaining('không còn trong sổ'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await _settle(tester);
      expect(find.text('Có nên nhận việc mới?'), findsNothing);
      await _unmount(tester);
    });
  });

  group('xóa', () {
    Finder trash(int index) =>
        find.byIcon(Icons.delete_outline_rounded).at(index);

    testWidgets('xác nhận rồi xóa: quẻ biến mất, thông báo', (tester) async {
      await _pump(tester, setup: _seed);
      await tester.tap(trash(0));
      await _settle(tester);
      expect(find.text('Xóa lá quẻ này?'), findsOneWidget);
      expect(
        find.textContaining('Xu đã dùng để luận giải không được hoàn lại'),
        findsOneWidget,
      );
      expect(_repo.deletedIds, isEmpty, reason: 'chưa xác nhận');
      await tester.tap(find.text('Xóa lá quẻ'));
      await _settle(tester);
      await _settle(tester);
      expect(_repo.deletedIds, ['r1']);
      expect(find.text('Có nên nhận việc mới?'), findsNothing);
      expect(find.text('Mua nhà năm nay được không?'), findsOneWidget);
      expect(find.text('Đã xóa khỏi Sổ Quẻ.'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('"Giữ lại": không xóa', (tester) async {
      await _pump(tester, setup: _seed);
      await tester.tap(trash(1));
      await _settle(tester);
      await tester.tap(find.text('Giữ lại'));
      await _settle(tester);
      expect(_repo.deletedIds, isEmpty);
      expect(find.text('Mua nhà năm nay được không?'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('xóa lỗi: quẻ còn nguyên, báo lỗi', (tester) async {
      await _pump(tester, setup: _seed);
      _repo.deleteError = KdException.of(KdErrorKind.offline);
      await tester.tap(trash(1));
      await _settle(tester);
      await tester.tap(find.text('Xóa lá quẻ'));
      await _settle(tester);
      expect(find.text('Mua nhà năm nay được không?'), findsOneWidget);
      expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
      await _unmount(tester);
    });
  });

  for (final width in [288.0, 320.0, 412.0]) {
    testWidgets('không tràn ở ${width.toInt()}px, chữ lớn 1.6×', (
      tester,
    ) async {
      await _pump(tester, setup: _seed, size: Size(width, 760), textScale: 1.6);
      expect(find.text('Có nên nhận việc mới?'), findsOneWidget);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await _settle(tester);
      expect(tester.takeException(), isNull);
      await _unmount(tester);
    });
  }

  testWidgets('trợ năng: sổ quẻ có vùng chạm và nhãn đạt chuẩn', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, setup: _seed);
    await expectAccessible(tester);
    handle.dispose();
    await _unmount(tester);
  });
}
