// Phần Tư Vấn dùng bộ giả hoàn toàn: không có lệnh trả phí nào ra mạng.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/core/theme/mystic_theme.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/phong_thuy/data/phong_thuy_repository.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_error.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_request.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_room_meta.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/pages/pt_hub_page.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_advisor_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_analysis_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_entitlement_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_hub_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_loan_dau_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_rooms_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/state/pt_advisor_state.dart';
import 'package:tuvicuatoi/features/phong_thuy/state/pt_hub_state.dart';

import 'pt_fake_repository.dart';

AuthSession _session(String id) => AuthSession(
  token: 't-$id',
  user: AuthUser.fromJson({'id': id, 'fullName': 'Người thử'}),
);

class _Auth extends AuthController {
  _Auth(this.id);

  final String? id;

  @override
  Future<AuthSession?> build() async => id == null ? null : _session(id!);

  void signIn(String? id) =>
      state = AsyncData(id == null ? null : _session(id));
}

Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

Future<(ProviderContainer, FakePtWalletRepository, _Auth)> _setUp({
  String? user = 'u1',
  int balance = 1000,
}) async {
  final repo = FakePtWalletRepository()
    ..balance = balance
    ..authenticated = user != null;
  final auth = _Auth(user);
  final container = ProviderContainer(
    overrides: [
      authControllerProvider.overrideWith(() => auth),
      phongThuyRepositoryProvider.overrideWithValue(repo),
      ptAnalyzeDebounceProvider.overrideWithValue(Duration.zero),
    ],
  );
  addTearDown(container.dispose);
  await container.read(authControllerProvider.future);
  container.listen(ptEntitlementProvider, (_, _) {});
  container.listen(ptAdviceProvider, (_, _) {});
  await _settle();
  return (container, repo, auth);
}

void _fillHouse(ProviderContainer c) {
  c.read(ptMeasureProvider.notifier).setFacing(135);
  c.read(ptRoomsProvider.notifier)
    ..setDegree(90)
    ..lock();
  c.read(ptLoanDauProvider.notifier).toggle('LD_XUYEN_TAM');
  c.read(ptAdvisorFormProvider.notifier)
    ..setPropertyType(PtPropertyType.chungCu)
    ..setFocus('Muốn ngủ ngon hơn');
}

PtAdviceState _advice(ProviderContainer c) => c.read(ptAdviceProvider);

void main() {
  group('Xin tư vấn', () {
    test(
      'gửi đủ hướng, phòng, lỗi, loại nhà, ghi chú; cập nhật số dư',
      () async {
        final (c, repo, _) = await _setUp();
        _fillHouse(c);
        await c.read(ptAdviceProvider.notifier).submit();
        await _settle();

        final sent = repo.adviceRequests.single.toJson();
        expect(sent['facingDeg'], 135.0);
        expect(sent['propertyType'], 'chung_cu');
        expect(sent['userFocus'], 'Muốn ngủ ngon hơn');
        expect(sent['loanDauIssueCodes'], ['LD_XUYEN_TAM']);
        expect(sent['measuredRooms'], [
          {'roomType': PtRoomType.livingRoom.api, 'degree': 90.0},
        ]);
        expect(_advice(c).advice!.sections, hasLength(2));
        expect(_advice(c).phase, PtAdvicePhase.idle);
        expect(c.read(ptEntitlementProvider).entitlement!.coinBalance, 700);
        expect(
          c.read(authControllerProvider).asData!.value!.user.coinBalance,
          700,
        );
      },
    );

    test('bấm lặp khi đang chạy chỉ gửi một lần', () async {
      final (c, repo, _) = await _setUp();
      repo.adviseGate = newGate();
      final controller = c.read(ptAdviceProvider.notifier);
      final first = controller.submit();
      final second = controller.submit();
      expect(_advice(c).running, isTrue);
      repo.adviseGate!.complete();
      await Future.wait([first, second]);
      expect(repo.adviceRequests, hasLength(1));
    });

    test('khách và người thiếu Xu không gửi được', () async {
      final (guest, guestRepo, _) = await _setUp(user: null);
      await guest.read(ptAdviceProvider.notifier).submit();
      expect(guestRepo.adviceRequests, isEmpty);

      final (poor, poorRepo, _) = await _setUp(balance: 100);
      await poor.read(ptAdviceProvider.notifier).submit();
      expect(poorRepo.adviceRequests, isEmpty);
      expect(poor.read(ptEntitlementProvider).entitlement!.shortfall, 200);
    });

    test(
      'mất mạng giữa chừng: báo chưa chắc, đọc lại số dư, giữ bài cũ',
      () async {
        final (c, repo, _) = await _setUp();
        final controller = c.read(ptAdviceProvider.notifier);
        await controller.submit();
        await _settle();
        final old = _advice(c).advice;

        repo.adviseError = PtException.of(PtErrorKind.timeout);
        final before = repo.entitlementCalls;
        await controller.submit();
        await _settle();
        expect(_advice(c).phase, PtAdvicePhase.failed);
        expect(_advice(c).uncertain, isTrue);
        expect(_advice(c).advice, same(old));
        expect(repo.entitlementCalls, greaterThan(before));
        // Không tự gửi lại.
        expect(repo.adviceRequests, hasLength(2));
      },
    );

    test('máy chủ báo đã hoàn Xu thì không còn nghi ngờ', () async {
      final (c, repo, _) = await _setUp();
      repo.adviseError = PtException.of(PtErrorKind.server, refunded: true);
      await c.read(ptAdviceProvider.notifier).submit();
      expect(_advice(c).uncertain, isFalse);
      expect(_advice(c).error!.message, contains('hoàn lại'));
    });

    test('bài rỗng coi như lỗi chưa chắc', () async {
      final (c, repo, _) = await _setUp();
      repo.adviceText = '   ';
      await c.read(ptAdviceProvider.notifier).submit();
      expect(_advice(c).phase, PtAdvicePhase.failed);
      expect(_advice(c).uncertain, isTrue);
    });

    test('đổi thông số nhà thì bài cũ; chỉ đổi ghi chú thì không', () async {
      final (c, _, _) = await _setUp();
      await c.read(ptAdviceProvider.notifier).submit();
      bool stale() => _advice(c).isStale(c.read(ptAdviseHouseProvider));
      expect(stale(), isFalse);
      c.read(ptAdvisorFormProvider.notifier).setFocus('câu khác');
      expect(stale(), isFalse);
      c.read(ptMeasureProvider.notifier).setFacing(90);
      expect(stale(), isTrue);
    });

    test('ghi chú bị cắt còn 300 ký tự', () async {
      final (c, _, _) = await _setUp();
      c.read(ptAdvisorFormProvider.notifier).setFocus('a' * 500);
      expect(c.read(ptAdvisorFormProvider).focus, hasLength(300));
    });
  });

  group('Đổi tài khoản', () {
    test('khách đăng nhập vẫn giữ số đo đã nhập', () async {
      final (c, _, auth) = await _setUp(user: null);
      _fillHouse(c);
      auth.signIn('u1');
      await _settle();
      expect(c.read(ptMeasureProvider).facingDeg, 135);
      expect(c.read(ptRoomsProvider).locked, isNotEmpty);
      expect(c.read(ptLoanDauProvider), {'LD_XUYEN_TAM'});
      expect(c.read(ptAdvisorFormProvider).focus, 'Muốn ngủ ngon hơn');
    });

    test('đăng xuất thì xoá số đo và bài của người trước', () async {
      final (c, _, auth) = await _setUp();
      _fillHouse(c);
      await c.read(ptAdviceProvider.notifier).submit();
      auth.signIn(null);
      await _settle();
      expect(_advice(c).advice, isNull);
      expect(c.read(ptMeasureProvider).facingDeg, 180);
      expect(c.read(ptRoomsProvider).locked, isEmpty);
      expect(c.read(ptLoanDauProvider), isEmpty);
      expect(c.read(ptAdvisorFormProvider).focus, isEmpty);
    });

    test('bài về sau khi đã đổi tài khoản thì bỏ', () async {
      final (c, repo, auth) = await _setUp();
      repo.adviseGate = newGate();
      final pending = c.read(ptAdviceProvider.notifier).submit();
      auth.signIn('u2');
      await _settle();
      repo.adviseGate!.complete();
      await pending;
      await _settle();
      expect(_advice(c).advice, isNull);
      expect(_advice(c).running, isFalse);
    });
  });

  group('Màn Tư Vấn', () {
    testWidgets('khách: thấy giá, bấm thì sang đăng nhập, không gọi tư vấn', (
      tester,
    ) async {
      final repo = await _pump(tester, user: null);
      expect(
        find.textContaining('300 Xu / lượt · Đăng nhập để nhận tư vấn'),
        findsOneWidget,
      );
      await _tap(tester, _submit);
      expect(find.text('LOGIN /phong-thuy?part=tu-van'), findsOneWidget);
      expect(repo.adviceRequests, isEmpty);
      await _unmount(tester);
    });

    testWidgets('xác nhận rồi mới trừ Xu; bài hiện từng phần, sao chép được', (
      tester,
    ) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      final repo = await _pump(tester);
      expect(find.textContaining('Ví hiện có 1.000 Xu'), findsOneWidget);
      await _tap(tester, find.text('Kê giường ngủ sâu giấc'));

      await _tap(tester, _submit);
      expect(find.text('Nhận tư vấn nhà ở'), findsOneWidget);
      expect(find.textContaining('Trừ 300 Xu'), findsOneWidget);
      await _tap(tester, find.text('Để sau'));
      expect(repo.adviceRequests, isEmpty);

      await _tap(tester, _submit);
      await _tap(tester, find.text('Tư vấn · 300 Xu'));
      expect(repo.adviceRequests.single.userFocus, contains('giường ngủ'));
      expect(find.text('Tổng quan ngôi nhà'), findsOneWidget);
      expect(find.text('Góc nên tận dụng'), findsOneWidget);
      expect(
        find.text('AI Kiến trúc sư không gian · Đã trừ 300 Xu'),
        findsOneWidget,
      );
      expect(find.textContaining('Ví hiện có 700 Xu'), findsOneWidget);
      expect(find.textContaining('vừa thay đổi'), findsNothing);

      await _tap(tester, find.text('Sao chép bài tư vấn'));
      expect(copied.single, repo.adviceText);

      await _tap(tester, find.text('Căn hộ chung cư'));
      expect(find.textContaining('vừa thay đổi'), findsOneWidget);
      expect(find.text('Cập Nhật Tư Vấn Kiến Trúc'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('đang chờ thì hiện vòng quay, không có nút bấm lại', (
      tester,
    ) async {
      final repo = await _pump(tester)
        ..adviseGate = newGate();
      await _tap(tester, _submit);
      await _tap(tester, find.text('Tư vấn · 300 Xu'));
      expect(find.text('Đang tổng hợp gợi ý...'), findsOneWidget);
      expect(_submit, findsNothing);
      repo.adviseGate!.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Đang tổng hợp gợi ý...'), findsNothing);
      expect(_submit, findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('thiếu Xu: nhắc số thiếu, bảng xác nhận dẫn sang nạp Xu', (
      tester,
    ) async {
      final repo = await _pump(tester, balance: 100);
      expect(find.textContaining('Thiếu 200 Xu'), findsOneWidget);
      await _tap(tester, _submit);
      await _tap(tester, find.text('Nạp thêm Xu'));
      expect(find.text('PACKAGES'), findsOneWidget);
      expect(repo.adviceRequests, isEmpty);
      await _unmount(tester);
    });

    testWidgets('mất kết nối: báo có thể đã trừ Xu, không tự gửi lại', (
      tester,
    ) async {
      final repo = await _pump(tester)
        ..adviseError = PtException.of(PtErrorKind.offline);
      await _tap(tester, _submit);
      await _tap(tester, find.text('Tư vấn · 300 Xu'));
      expect(find.textContaining('có thể đã trừ Xu'), findsOneWidget);
      expect(repo.adviceRequests, hasLength(1));
      await _unmount(tester);
    });

    testWidgets('mua combo: chỉ sau khi xác nhận; lượt sau miễn phí', (
      tester,
    ) async {
      final repo = await _pump(tester, balance: 1500);
      final combo = find.text('Combo 5 lượt · 1.200 Xu (-20%)');
      await _tap(tester, combo);
      await _tap(tester, find.text('Để sau'));
      expect(repo.packCalls, 0);
      await _tap(tester, combo);
      await _tap(tester, find.text('Mua · 1.200 Xu'));
      expect(repo.packCalls, 1);
      expect(find.text('Miễn phí từ Combo (còn 5 lượt).'), findsOneWidget);
      await _tap(tester, _submit);
      expect(find.text('Dùng 1 lượt Combo (còn 5 lượt).'), findsOneWidget);
      await _tap(tester, find.text('Nhận tư vấn'));
      expect(find.text('Miễn phí từ Combo (còn 4 lượt).'), findsOneWidget);
      expect(repo.balance, 300);
      await _unmount(tester);
    });

    testWidgets('mua combo khi thiếu Xu thì chỉ nhắc nạp', (tester) async {
      final repo = await _pump(tester, balance: 500);
      await _tap(tester, find.text('Combo 5 lượt · 1.200 Xu (-20%)'));
      expect(find.textContaining('Cần 1.200 Xu để mua combo'), findsOneWidget);
      expect(find.text('Nạp Xu'), findsOneWidget);
      expect(repo.packCalls, 0);
      await _unmount(tester);
    });

    testWidgets('mỗi dòng thông tin gửi kèm dẫn tới phần bổ sung', (
      tester,
    ) async {
      await _pump(tester);
      expect(find.text('Chưa tích lỗi nào'), findsOneWidget);
      expect(find.textContaining('không xét hợp tuổi'), findsOneWidget);
      for (final (row, title) in [
        ('facing', 'La Bàn & Hướng Nhà'),
        ('rooms', 'Đo Từng Phòng'),
        ('issues', '12 Lỗi Không Gian'),
      ]) {
        await _tap(tester, find.byKey(ValueKey('pt-context-$row')));
        expect(find.text(title), findsWidgets);
        expect(_submit, findsNothing);
        await _tap(tester, find.text('5. Tư Vấn'));
        expect(_submit, findsOneWidget);
      }
      await _tap(tester, find.byKey(const ValueKey('pt-context-owner')));
      expect(find.text('Thông tin nhà'), findsOneWidget);
      await _unmount(tester);
    });

    for (final width in [288.0, 360.0, 412.0]) {
      for (final scale in [1.0, 1.6]) {
        testWidgets('không tràn ở ${width.toInt()} · chữ x$scale', (
          tester,
        ) async {
          await _pump(tester, size: Size(width, 700), scale: scale);
          await _tap(tester, _submit);
          await _tap(tester, find.text('Tư vấn · 300 Xu'));
          expect(find.text('Tổng quan ngôi nhà'), findsOneWidget);
          expect(tester.takeException(), isNull);
          await _unmount(tester);
        });
      }
    }
  });
}

final _submit = find.byKey(const ValueKey('pt-advice-submit'));

Future<FakePtWalletRepository> _pump(
  WidgetTester tester, {
  String? user = 'u1',
  int balance = 1000,
  Size size = const Size(390, 3600),
  double scale = 1,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final repo = FakePtWalletRepository()
    ..balance = balance
    ..authenticated = user != null;
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const PtHubPage(initialPart: PtHubPart.advisor),
      ),
      GoRoute(
        path: '/login',
        builder: (_, state) => Scaffold(
          body: Text('LOGIN ${state.uri.queryParameters['redirect']}'),
        ),
      ),
      GoRoute(
        path: '/wallet/packages',
        builder: (_, _) => const Scaffold(body: Text('PACKAGES')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => _Auth(user)),
        phongThuyRepositoryProvider.overrideWithValue(repo),
        ptAnalyzeDebounceProvider.overrideWithValue(Duration.zero),
      ],
      child: MaterialApp.router(
        theme: MysticTheme.dark,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
    ),
  );
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  return repo;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}
