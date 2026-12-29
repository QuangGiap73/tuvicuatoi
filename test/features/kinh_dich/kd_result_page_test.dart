import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kinh_dich_repository.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_entitlement.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_error.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/pages/kd_hub_page.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/pages/kd_result_page.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_cast_provider.dart';

import 'kd_cast_flow_fakes.dart';

const _question = 'Có nên nhận việc mới?';

AuthSession _session({int coins = 1000}) => AuthSession(
  token: 't',
  user: AuthUser(
    id: 'u1',
    email: 'a@example.com',
    fullName: 'Người thử',
    coinBalance: coins,
    isPremium: false,
    role: 'member',
    authProvider: 'credentials',
  ),
);

class _Auth extends AuthController {
  _Auth(this.session);
  final AuthSession? session;

  @override
  Future<AuthSession?> build() async => session;
}

late FakeKdRepo _repo;
late ProviderContainer _container;
late GoRouter _router;

Future<void> _pump(
  WidgetTester tester, {
  AuthSession? session,
  Size size = const Size(390, 4000),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _repo = FakeKdRepo();
  _router = GoRouter(
    initialLocation: AppRoute.kinhDich,
    routes: [
      GoRoute(
        path: AppRoute.kinhDich,
        builder: (_, _) => const KdHubPage(),
        routes: [
          GoRoute(path: 'result', builder: (_, _) => const KdResultPage()),
        ],
      ),
      GoRoute(
        path: AppRoute.login,
        builder: (_, _) => const Scaffold(body: Text('TRANG ĐĂNG NHẬP')),
      ),
      GoRoute(
        path: AppRoute.coinPackages,
        builder: (_, _) => const Scaffold(body: Text('TRANG NẠP XU')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => _Auth(session)),
        kinhDichRepositoryProvider.overrideWithValue(_repo),
        kdRandomProvider.overrideWithValue(
          ScriptedRandom(const [true, false, false]),
        ),
        kdClockProvider.overrideWithValue(() => DateTime(2026, 3, 1, 9, 30)),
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
  _container = ProviderScope.containerOf(
    tester.element(find.byType(KdHubPage)),
  );
  await tester.pump();
}

Future<void> _scrollTap(WidgetTester tester, Finder finder) async {
  // Trang dựng lười: khối chưa dựng thì cuộn tới trước.
  if (finder.evaluate().isEmpty) {
    final scrollable = find
        .descendant(
          of: find.byType(KdResultPage),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.drag(scrollable, const Offset(0, 5000)); // về đầu trang
    await tester.pump(const Duration(milliseconds: 300));
    await tester.scrollUntilVisible(finder, 300, scrollable: scrollable);
  }
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(finder.first);
  await tester.pump(const Duration(milliseconds: 300));
}

/// Gieo nhanh 6 hào → lập lá quẻ → dừng ở màn lá quẻ.
Future<void> _openResult(
  WidgetTester tester, {
  String question = _question,
  String? tab = 'Luận giải',
}) async {
  if (question.isNotEmpty) {
    await tester.enterText(find.byType(TextField), question);
  }
  await _scrollTap(tester, find.text('Gieo nhanh 6 hào'));
  await _scrollTap(tester, find.text('Lập Lá Quẻ'));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await _selectTab(tester, tab);
}

/// Mở thẳng màn lá quẻ không qua phòng gieo (dùng cho các màn hình hẹp).
Future<void> _openResultDirect(
  WidgetTester tester, {
  String? tab = 'Luận giải',
}) async {
  final cast = _container.read(kdCastProvider.notifier)
    ..setQuestion(_question)
    ..quickFill();
  await cast.submit();
  _router.push(AppRoute.kinhDichResult);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await _selectTab(tester, tab);
}

/// Chọn một tab của lá quẻ (thanh tab ghim phía trên, không cần cuộn).
Future<void> _selectTab(WidgetTester tester, String? tab) async {
  if (tab == null) return;
  await tester.tap(find.text(tab));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await _scrollTap(tester, find.text(text));
  await _settle(tester);
}

Future<void> _tapContaining(WidgetTester tester, String text) async {
  await _scrollTap(tester, find.textContaining(text));
  await _settle(tester);
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  group('xem lá quẻ', () {
    testWidgets('mở ra ở tab Lời quẻ: Chu Hy, đoạn chính và tham khảo', (
      tester,
    ) async {
      await _pump(tester);
      await _openResult(tester, tab: null);
      expect(find.text('Lá Quẻ & Luận Giải'), findsOneWidget);
      for (final t in ['Lời quẻ', 'Lục Hào', 'Luận giải']) {
        expect(find.text(t), findsOneWidget);
      }
      expect(find.text('CHU HY BẢN NGHĨA'), findsOneWidget);
      expect(find.text('ĐỌC CHÍNH'), findsWidgets);
      expect(find.text('THAM KHẢO'), findsWidgets);
      // Đầu thẻ nằm trong mọi tab; hai tab kia chưa dựng.
      expect(find.textContaining('CHỦ #'), findsOneWidget);
      expect(find.text('BẢNG NẠP GIÁP LỤC HÀO'), findsNothing);
      expect(find.text('LUẬN GIẢI CHUYÊN SÂU'), findsNothing);
      await _unmount(tester);
    });

    testWidgets('đổi tab: mỗi tab một nội dung, đầu thẻ vẫn còn', (
      tester,
    ) async {
      await _pump(tester);
      await _openResult(tester, tab: 'Lục Hào');
      expect(find.text('BẢNG NẠP GIÁP LỤC HÀO'), findsOneWidget);
      expect(find.text('CHU HY BẢN NGHĨA'), findsNothing);
      expect(find.textContaining('CHỦ #'), findsOneWidget);
      await _selectTab(tester, 'Luận giải');
      expect(find.text('LUẬN GIẢI CHUYÊN SÂU'), findsOneWidget);
      expect(find.text('BẢNG NẠP GIÁP LỤC HÀO'), findsNothing);
      expect(find.textContaining('CHỦ #'), findsOneWidget);
      await _selectTab(tester, 'Lời quẻ');
      expect(find.text('CHU HY BẢN NGHĨA'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('lời nhắc cuối tab Lời quẻ đưa sang tab Luận giải AI', (
      tester,
    ) async {
      await _pump(tester);
      await _openResult(tester, tab: null);
      await _tapText(tester, 'Xem luận giải AI');
      expect(find.text('LUẬN GIẢI CHUYÊN SÂU'), findsOneWidget);
      expect(find.text('CHU HY BẢN NGHĨA'), findsNothing);
      await _unmount(tester);
    });

    testWidgets('mỗi tab nhớ vị trí cuộn của mình', (tester) async {
      await _pump(tester, size: const Size(390, 640));
      await _openResultDirect(tester, tab: 'Lục Hào');
      double offset() => tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(KdResultPage),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position
          .pixels;
      await tester.drag(
        find
            .descendant(
              of: find.byType(KdResultPage),
              matching: find.byType(Scrollable),
            )
            .first,
        const Offset(0, -300),
      );
      await tester.pump(const Duration(milliseconds: 300));
      final saved = offset();
      expect(saved, greaterThan(100), reason: 'đã cuộn xuống');
      await _selectTab(tester, 'Lời quẻ');
      expect(offset(), 0, reason: 'tab kia bắt đầu từ đầu');
      await _selectTab(tester, 'Lục Hào');
      expect(offset(), saved, reason: 'quay lại thì nhớ vị trí cuộn');
      await _unmount(tester);
    });

    testWidgets(
      'Bảng Nạp Giáp: 6 hào, Thế/Ứng, dòng hào động; bấm mở chi tiết',
      (tester) async {
        await _pump(tester);
        await _openResult(tester, tab: 'Lục Hào');
        for (var i = 1; i <= 6; i++) {
          expect(find.text('H$i'), findsWidgets, reason: 'hào $i');
        }
        expect(find.textContaining('Biến:'), findsOneWidget);
        expect(find.text('Thế'), findsWidgets);
        expect(find.text('Ứng'), findsWidgets);

        await tester.tap(find.textContaining('Biến:').first);
        await _settle(tester);
        expect(find.textContaining('Lục Thần'), findsWidgets);
        await _unmount(tester);
      },
    );
  });

  group('khách (chưa đăng nhập)', () {
    testWidgets('xem được lá quẻ, bấm Luận giải / Lưu thì đưa tới đăng nhập', (
      tester,
    ) async {
      await _pump(tester);
      await _openResult(tester);
      expect(find.text('Đăng nhập để luận giải'), findsOneWidget);
      await _tapText(tester, 'Đăng nhập để luận giải');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('TRANG ĐĂNG NHẬP'), findsOneWidget);
      final uri = _router.state.uri;
      expect(uri.path, AppRoute.login);
      expect(uri.queryParameters['redirect'], AppRoute.kinhDichResult);
      expect(_repo.interpretRequests, isEmpty);
      expect(_repo.saveRequests, isEmpty);
      expect(_repo.entitlementCalls, 0);
      await _unmount(tester);
    });

    testWidgets('bấm Lưu Sổ Quẻ khi chưa đăng nhập: không gọi lưu', (
      tester,
    ) async {
      await _pump(tester);
      await _openResult(tester);
      await _tapText(tester, 'Lưu Sổ Quẻ');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('TRANG ĐĂNG NHẬP'), findsOneWidget);
      expect(_repo.saveRequests, isEmpty);
      await _unmount(tester);
    });
  });

  group('luận giải bằng Xu', () {
    testWidgets('xác nhận → đúng một lần gọi, hiện bài luận, cập nhật số dư', (
      tester,
    ) async {
      await _pump(tester, session: _session());
      await _openResult(tester);
      await _tapContaining(tester, 'Luận giải · 250 Xu');
      expect(find.text('Luận giải chuyên sâu'), findsOneWidget);
      expect(_repo.interpretRequests, isEmpty, reason: 'chưa bấm xác nhận');
      expect(find.text('“$_question”'), findsWidgets);

      await tester.tap(find.text('Luận giải · 250 Xu').last);
      await _settle(tester);
      await tester.pump(const Duration(milliseconds: 400));
      expect(_repo.interpretRequests, hasLength(1));
      final sent = _repo.interpretRequests.single;
      expect(sent.question, _question);
      expect(sent.cast.lines, List.filled(6, 7));
      expect(find.textContaining('thời cơ'), findsOneWidget);
      expect(find.textContaining('Đã dùng 250 Xu'), findsOneWidget);
      expect(
        _container.read(authControllerProvider).value!.user.coinBalance,
        750,
      );
      await _unmount(tester);
    });

    testWidgets('bấm "Để sau": không gọi luận giải, không trừ Xu', (
      tester,
    ) async {
      await _pump(tester, session: _session());
      await _openResult(tester);
      await _tapContaining(tester, 'Luận giải · 250 Xu');
      await tester.tap(find.text('Để sau'));
      await _settle(tester);
      expect(_repo.interpretRequests, isEmpty);
      expect(
        _container.read(authControllerProvider).value!.user.coinBalance,
        1000,
      );
      await _unmount(tester);
    });

    testWidgets('chưa nhập câu hỏi: hỏi trước, rồi mới tới bảng xác nhận', (
      tester,
    ) async {
      await _pump(tester, session: _session());
      await _openResult(tester, question: '');
      await _tapContaining(tester, 'Luận giải · 250 Xu');
      expect(find.text('Điều bạn đang hỏi'), findsOneWidget);
      expect(find.text('Luận giải chuyên sâu'), findsNothing);
      await tester.enterText(find.byType(TextField).last, 'Việc nhà năm nay');
      await tester.pump();
      await tester.tap(find.text('Tiếp tục'));
      await _settle(tester);
      expect(find.text('Luận giải chuyên sâu'), findsOneWidget);
      expect(_repo.interpretRequests, isEmpty);
      await _unmount(tester);
    });

    testWidgets('không đủ Xu: nút là "Nạp thêm Xu", không gọi luận giải', (
      tester,
    ) async {
      await _pump(tester, session: _session(coins: 100));
      _repo.entitlementValue = fakeEntitlement(coins: 100);
      await _openResult(tester);
      await _tapContaining(tester, 'Luận giải · 250 Xu');
      expect(find.text('Nạp thêm Xu'), findsOneWidget);
      expect(
        find.text('Luận giải · 250 Xu'),
        findsOneWidget,
        reason: 'chỉ nút ở thẻ',
      );
      await tester.tap(find.text('Nạp thêm Xu'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.text('TRANG NẠP XU'), findsOneWidget);
      expect(_repo.interpretRequests, isEmpty);
      await _unmount(tester);
    });

    testWidgets('dùng lượt combo: "Luận giải ngay", không trừ Xu', (
      tester,
    ) async {
      await _pump(tester, session: _session());
      _repo.entitlementValue = fakeEntitlement(
        packCredits: 3,
        source: KdChargeSource.packCredit,
      );
      await _openResult(tester);
      await _tapContaining(tester, 'dùng 1 lượt combo');
      expect(find.textContaining('còn 3 lượt'), findsOneWidget);
      await tester.tap(find.text('Luận giải ngay'));
      await _settle(tester);
      expect(_repo.interpretRequests, hasLength(1));
      expect(find.textContaining('Đã dùng 1 lượt combo'), findsOneWidget);
      expect(
        _container.read(authControllerProvider).value!.user.coinBalance,
        1000,
      );
      await _unmount(tester);
    });

    testWidgets('máy chủ báo lỗi đã hoàn Xu: nói rõ, và không tự gửi lại', (
      tester,
    ) async {
      await _pump(tester, session: _session());
      _repo.interpretError = KdException.of(
        KdErrorKind.upstream,
        refunded: true,
      );
      await _openResult(tester);
      await _tapContaining(tester, 'Luận giải · 250 Xu');
      await tester.tap(find.text('Luận giải · 250 Xu').last);
      await _settle(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(_repo.interpretRequests, hasLength(1));
      expect(find.textContaining('hoàn lại'), findsWidgets);

      // Thử lại phải đi qua bảng xác nhận lần nữa.
      _repo.interpretError = null;
      await _tapContaining(tester, 'Luận giải · 250 Xu');
      expect(find.text('Luận giải chuyên sâu'), findsOneWidget);
      expect(_repo.interpretRequests, hasLength(1));
      await tester.tap(find.text('Luận giải · 250 Xu').last);
      await _settle(tester);
      expect(_repo.interpretRequests, hasLength(2));
      await _unmount(tester);
    });

    testWidgets(
      'mất mạng giữa chừng: báo chưa chắc, kiểm tra lại số dư, không tự gửi lại',
      (tester) async {
        await _pump(tester, session: _session());
        _repo.interpretError = KdException.of(KdErrorKind.offline);
        await _openResult(tester);
        final before = _repo.entitlementCalls;
        await _tapContaining(tester, 'Luận giải · 250 Xu');
        await tester.tap(find.text('Luận giải · 250 Xu').last);
        await _settle(tester);
        await tester.pump(const Duration(seconds: 1));
        expect(_repo.interpretRequests, hasLength(1));
        expect(find.textContaining('không tự gửi lại'), findsOneWidget);
        expect(_repo.entitlementCalls, greaterThan(before));
        await _unmount(tester);
      },
    );
  });

  group('mua combo', () {
    testWidgets('xác nhận → một lần mua, không tự luận giải', (tester) async {
      await _pump(tester, session: _session(coins: 1500));
      _repo.entitlementValue = fakeEntitlement(coins: 1500);
      await _openResult(tester);
      await _tapContaining(tester, 'Luận giải · 250 Xu');
      await _tapContaining(tester, 'combo');
      expect(find.text('Mua combo luận giải'), findsOneWidget);
      expect(_repo.purchaseCalls, 0);
      await tester.tap(find.textContaining('Mua · 1.000 Xu'));
      await _settle(tester);
      expect(_repo.purchaseCalls, 1);
      expect(_repo.interpretRequests, isEmpty);
      expect(
        _container.read(authControllerProvider).value!.user.coinBalance,
        500,
      );
      await _unmount(tester);
    });
  });

  group('lưu sổ quẻ', () {
    testWidgets('lưu rồi "Đã lưu"; luận giải xong thì "Cập nhật" cùng một id', (
      tester,
    ) async {
      await _pump(tester, session: _session());
      await _openResult(tester);
      await _tapText(tester, 'Lưu Sổ Quẻ');
      expect(_repo.saveRequests, hasLength(1));
      expect(_repo.saveRequests.single.question, _question);
      expect(_repo.saveRequests.single.interpretation, isNull);
      expect(find.text('Đã lưu'), findsOneWidget);

      await _tapContaining(tester, 'Luận giải · 250 Xu');
      await tester.tap(find.text('Luận giải · 250 Xu').last);
      await _settle(tester);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Cập nhật Sổ Quẻ'), findsOneWidget);

      await _tapText(tester, 'Cập nhật Sổ Quẻ');
      expect(_repo.saveRequests, hasLength(2));
      expect(_repo.saveRequests.last.id, 'saved-1');
      expect(_repo.saveRequests.last.interpretation, isNotNull);
      expect(find.text('Đã lưu'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('lưu lỗi: báo lỗi, vẫn bấm lưu lại được', (tester) async {
      await _pump(tester, session: _session());
      _repo.saveError = KdException.of(KdErrorKind.offline);
      await _openResult(tester);
      await _tapText(tester, 'Lưu Sổ Quẻ');
      expect(find.text('Đã lưu'), findsNothing);
      expect(find.text('Lưu Sổ Quẻ'), findsOneWidget);
      _repo.saveError = null;
      await _tapText(tester, 'Lưu Sổ Quẻ');
      expect(find.text('Đã lưu'), findsOneWidget);
      await _unmount(tester);
    });
  });

  group('thoát màn lá quẻ', () {
    testWidgets(
      'có bài luận chưa lưu: hỏi trước; "Thoát, không lưu" thì rời đi',
      (tester) async {
        await _pump(tester, session: _session());
        await _openResult(tester);
        await _tapContaining(tester, 'Luận giải · 250 Xu');
        await tester.tap(find.text('Luận giải · 250 Xu').last);
        await _settle(tester);
        await tester.pump(const Duration(milliseconds: 400));

        await _tapText(tester, 'Gieo Quẻ Mới');
        expect(find.text('Bài luận giải chưa được lưu'), findsOneWidget);
        expect(find.text('Lá Quẻ & Luận Giải'), findsOneWidget);
        await tester.tap(find.text('Thoát, không lưu'));
        await tester.pumpAndSettle(const Duration(milliseconds: 100));
        expect(find.text('Phòng Gieo Quẻ'), findsOneWidget);
        expect(_repo.saveRequests, isEmpty);
        await _unmount(tester);
      },
    );

    testWidgets('"Lưu & thoát" lưu cả bài luận rồi rời đi', (tester) async {
      await _pump(tester, session: _session());
      await _openResult(tester);
      await _tapContaining(tester, 'Luận giải · 250 Xu');
      await tester.tap(find.text('Luận giải · 250 Xu').last);
      await _settle(tester);
      await tester.pump(const Duration(milliseconds: 400));

      await _tapText(tester, 'Gieo Quẻ Mới');
      await tester.tap(find.text('Lưu & thoát'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(_repo.saveRequests, hasLength(1));
      expect(_repo.saveRequests.single.interpretation, isNotNull);
      expect(find.text('Phòng Gieo Quẻ'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('"Lưu & thoát" gặp lỗi lưu: ở lại, không mất bài luận', (
      tester,
    ) async {
      await _pump(tester, session: _session());
      await _openResult(tester);
      await _tapContaining(tester, 'Luận giải · 250 Xu');
      await tester.tap(find.text('Luận giải · 250 Xu').last);
      await _settle(tester);
      await tester.pump(const Duration(milliseconds: 400));

      _repo.saveError = KdException.of(KdErrorKind.offline);
      await _tapText(tester, 'Gieo Quẻ Mới');
      await tester.tap(find.text('Lưu & thoát'));
      await _settle(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Lá Quẻ & Luận Giải'), findsOneWidget);
      expect(find.textContaining('thời cơ'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('chưa luận giải thì thoát thẳng, không hỏi', (tester) async {
      await _pump(tester, session: _session());
      await _openResult(tester);
      await _tapText(tester, 'Gieo Quẻ Mới');
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.text('Bài luận giải chưa được lưu'), findsNothing);
      expect(find.text('Phòng Gieo Quẻ'), findsOneWidget);
      await _unmount(tester);
    });
  });

  for (final width in [288.0, 320.0, 412.0]) {
    testWidgets('không tràn ở ${width.toInt()}px, chữ lớn 1.6×', (
      tester,
    ) async {
      await _pump(
        tester,
        session: _session(),
        size: Size(width, 760),
        textScale: 1.6,
      );
      await _openResultDirect(tester);
      await _tapContaining(tester, 'Luận giải · 250 Xu');
      expect(find.text('Luận giải chuyên sâu'), findsOneWidget);
      await tester.tap(find.text('Để sau'));
      await _settle(tester);
      expect(tester.takeException(), isNull);
      await _unmount(tester);
    });
  }

  testWidgets('trợ năng: cả 3 tab của lá quẻ (khách, đã đăng nhập) đạt chuẩn', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    await _openResult(tester, tab: null);
    for (final tab in ['Lời quẻ', 'Lục Hào', 'Luận giải']) {
      await _selectTab(tester, tab);
      await expectAccessible(tester);
    }
    await _unmount(tester);
    await _pump(tester, session: _session());
    await _openResultDirect(tester);
    await expectAccessible(tester);
    handle.dispose();
    await _unmount(tester);
  });

  testWidgets('trợ năng: bảng xác nhận luận giải đạt chuẩn', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, session: _session());
    await _openResultDirect(tester);
    await _tapContaining(tester, 'Luận giải · 250 Xu');
    expect(find.text('Luận giải chuyên sâu'), findsOneWidget);
    await expectAccessible(tester);
    handle.dispose();
    await tester.tap(find.text('Để sau'));
    await _settle(tester);
    await _unmount(tester);
  });
}
