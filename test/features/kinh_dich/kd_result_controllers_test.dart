import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kinh_dich_repository.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast_request.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_error.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_entitlement_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_interpret_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_result_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_save_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/state/kd_interpret_state.dart';
import 'package:tuvicuatoi/features/kinh_dich/state/kd_save_state.dart';

import 'kd_cast_flow_fakes.dart';
import 'kd_fixtures.dart';

AuthUser _user(String id, {int coins = 1000}) => AuthUser(
  id: id,
  email: 'a@example.com',
  fullName: 'A',
  coinBalance: coins,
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

  void signIn(AuthUser u) =>
      state = AsyncData(AuthSession(token: 't', user: u));
  void signOut() => state = const AsyncData(null);
}

const _question = 'Có nên nhận việc mới?';
const _request = KdCastRequest.threeCoins([7, 7, 9, 7, 8, 7]);

Future<({ProviderContainer c, FakeKdRepo repo, _Auth auth})> _make({
  AuthUser? user,
  bool open = true,
  String question = _question,
  void Function(FakeKdRepo repo)? setup,
}) async {
  final repo = FakeKdRepo();
  setup?.call(repo);
  final auth = _Auth(user);
  final c = ProviderContainer(
    overrides: [
      kinhDichRepositoryProvider.overrideWithValue(repo),
      authControllerProvider.overrideWith(() => auth),
    ],
  );
  addTearDown(c.dispose);
  c.listen(authControllerProvider, (_, _) {});
  c.listen(kdResultProvider, (_, _) {});
  c.listen(kdEntitlementProvider, (_, _) {});
  c.listen(kdInterpretProvider, (_, _) {});
  c.listen(kdSaveProvider, (_, _) {});
  await c.read(authControllerProvider.future);
  if (open) {
    c
        .read(kdResultProvider.notifier)
        .open(
          KdCast.fromBody(kdFixture('cast_one_moving')),
          request: _request,
          question: question,
        );
  }
  await Future<void>.delayed(Duration.zero);
  return (c: c, repo: repo, auth: auth);
}

void main() {
  group('luận giải (trừ Xu thật nên chặn kỹ)', () {
    test('đủ điều kiện: một lần gọi, trừ 250 Xu, ra bài luận', () async {
      final t = await _make(user: _user('u1'));
      await t.c.read(kdEntitlementProvider.notifier).refresh();
      await t.c.read(kdInterpretProvider.notifier).run();
      expect(t.repo.interpretRequests, hasLength(1));
      expect(t.repo.interpretRequests.single.question, _question);
      final s = t.c.read(kdInterpretProvider);
      expect(s.phase, KdInterpretPhase.done);
      expect(s.coinCost, 250);
      expect(t.c.read(kdEntitlementProvider).entitlement!.coinBalance, 750);
      expect(
        t.c.read(authControllerProvider).value!.user.coinBalance,
        750,
        reason: 'số dư toàn app khớp máy chủ',
      );
    });

    test('khách chưa đăng nhập: không gọi máy chủ', () async {
      final t = await _make();
      await t.c.read(kdInterpretProvider.notifier).run();
      expect(t.repo.interpretRequests, isEmpty);
      expect(t.repo.entitlementCalls, 0);
    });

    test('chưa biết quyền lợi: không gọi (không đoán giá)', () async {
      final t = await _make(
        user: _user('u1'),
        setup: (r) => r.entitlementError = KdException.of(KdErrorKind.offline),
      );
      await t.c.read(kdEntitlementProvider.notifier).refresh();
      await t.c.read(kdInterpretProvider.notifier).run();
      expect(t.repo.interpretRequests, isEmpty);
    });

    test('không đủ Xu: không gọi', () async {
      final t = await _make(user: _user('u1', coins: 100));
      t.repo.entitlementValue = fakeEntitlement(coins: 100);
      await t.c.read(kdEntitlementProvider.notifier).refresh();
      await t.c.read(kdInterpretProvider.notifier).run();
      expect(t.repo.interpretRequests, isEmpty);
    });

    test('câu hỏi quá ngắn: không gọi', () async {
      final t = await _make(user: _user('u1'), question: 'ab');
      await t.c.read(kdEntitlementProvider.notifier).refresh();
      await t.c.read(kdInterpretProvider.notifier).run();
      expect(t.repo.interpretRequests, isEmpty);
    });

    test('lá quẻ lưu từ trước (không có tham số gieo): không gọi', () async {
      final t = await _make(user: _user('u1'), open: false);
      t.c
          .read(kdResultProvider.notifier)
          .open(
            KdCast.fromBody(kdFixture('cast_one_moving')),
            question: _question,
          );
      await t.c.read(kdEntitlementProvider.notifier).refresh();
      await t.c.read(kdInterpretProvider.notifier).run();
      expect(t.repo.interpretRequests, isEmpty);
    });

    test('bấm đúp lúc đang chạy: chỉ một lần gọi', () async {
      final t = await _make(user: _user('u1'));
      await t.c.read(kdEntitlementProvider.notifier).refresh();
      final gate = Completer<void>();
      t.repo.interpretGate = gate.future;
      final first = t.c.read(kdInterpretProvider.notifier).run();
      await Future<void>.delayed(Duration.zero);
      expect(t.c.read(kdInterpretProvider).running, isTrue);
      final second = t.c.read(kdInterpretProvider.notifier).run();
      gate.complete();
      await Future.wait([first, second]);
      expect(t.repo.interpretRequests, hasLength(1));
    });

    test('mất mạng: báo chưa chắc, đọc lại số dư, không tự gửi lại', () async {
      final t = await _make(user: _user('u1'));
      await t.c.read(kdEntitlementProvider.notifier).refresh();
      final before = t.repo.entitlementCalls;
      t.repo.interpretError = KdException.of(KdErrorKind.offline);
      await t.c.read(kdInterpretProvider.notifier).run();
      await Future<void>.delayed(Duration.zero);
      final s = t.c.read(kdInterpretProvider);
      expect(s.phase, KdInterpretPhase.failed);
      expect(s.uncertain, isTrue);
      expect(t.repo.interpretRequests, hasLength(1));
      expect(t.repo.entitlementCalls, greaterThan(before));
    });

    test(
      'máy chủ báo đã hoàn Xu: không "chưa chắc", lời báo có chữ hoàn',
      () async {
        final t = await _make(user: _user('u1'));
        await t.c.read(kdEntitlementProvider.notifier).refresh();
        t.repo.interpretError = KdException.of(
          KdErrorKind.upstream,
          refunded: true,
        );
        await t.c.read(kdInterpretProvider.notifier).run();
        final s = t.c.read(kdInterpretProvider);
        expect(s.uncertain, isFalse);
        expect(s.error!.message, contains('hoàn lại'));
      },
    );

    test('mở lá quẻ khác thì bài luận cũ bị bỏ', () async {
      final t = await _make(user: _user('u1'));
      await t.c.read(kdEntitlementProvider.notifier).refresh();
      await t.c.read(kdInterpretProvider.notifier).run();
      expect(t.c.read(kdInterpretProvider).hasText, isTrue);
      t.c
          .read(kdResultProvider.notifier)
          .open(
            KdCast.fromBody(kdFixture('cast_static')),
            request: _request,
            question: _question,
          );
      await Future<void>.delayed(Duration.zero);
      expect(t.c.read(kdInterpretProvider).phase, KdInterpretPhase.idle);
    });

    test(
      'lá quẻ mở từ sổ kèm bài luận: hiện luôn, không cần trả thêm',
      () async {
        final t = await _make(user: _user('u1'), open: false);
        t.c
            .read(kdResultProvider.notifier)
            .open(
              KdCast.fromBody(kdFixture('cast_one_moving')),
              question: _question,
              savedId: 'abc',
              interpretation: 'Bài luận đã lưu.',
            );
        await Future<void>.delayed(Duration.zero);
        expect(t.c.read(kdInterpretProvider).text, 'Bài luận đã lưu.');
        expect(t.c.read(kdSaveProvider).phase, KdSavePhase.saved);
        expect(t.repo.interpretRequests, isEmpty);
      },
    );
  });

  group('mua combo (trừ 1.000 Xu thật)', () {
    test('đủ Xu: một lần mua, cộng 5 lượt', () async {
      final t = await _make(user: _user('u1', coins: 1500));
      t.repo.entitlementValue = fakeEntitlement(coins: 1500);
      final ent = t.c.read(kdEntitlementProvider.notifier);
      await ent.refresh();
      expect(await ent.purchasePack(), isNull);
      expect(t.repo.purchaseCalls, 1);
      final e = t.c.read(kdEntitlementProvider).entitlement!;
      expect(e.coinBalance, 500);
      expect(e.packCredits, 5);
    });

    test('thiếu Xu hoặc chưa biết quyền lợi: không gọi', () async {
      final t = await _make(
        user: _user('u1', coins: 900),
        setup: (r) => r.entitlementValue = fakeEntitlement(coins: 900),
      );
      final ent = t.c.read(kdEntitlementProvider.notifier);
      await ent.refresh();
      await ent.purchasePack();
      expect(t.repo.purchaseCalls, 0, reason: '900 < 1.000');

      final unknown = await _make(
        user: _user('u1', coins: 5000),
        setup: (r) => r.entitlementError = KdException.of(KdErrorKind.offline),
      );
      await unknown.c.read(kdEntitlementProvider.notifier).purchasePack();
      expect(unknown.repo.purchaseCalls, 0, reason: 'chưa biết quyền lợi');
    });

    test('bấm đúp: chỉ một lần mua', () async {
      final t = await _make(user: _user('u1', coins: 3000));
      t.repo.entitlementValue = fakeEntitlement(coins: 3000);
      final ent = t.c.read(kdEntitlementProvider.notifier);
      await ent.refresh();
      final a = ent.purchasePack();
      final b = ent.purchasePack();
      await Future.wait([a, b]);
      expect(t.repo.purchaseCalls, 1);
    });

    test('mất mạng: trả lỗi, đọc lại quyền lợi, không tự mua lại', () async {
      final t = await _make(user: _user('u1', coins: 3000));
      t.repo.entitlementValue = fakeEntitlement(coins: 3000);
      final ent = t.c.read(kdEntitlementProvider.notifier);
      await ent.refresh();
      final calls = t.repo.entitlementCalls;
      t.repo.purchaseError = KdException.of(KdErrorKind.timeout);
      final error = await ent.purchasePack();
      expect(error?.kind, KdErrorKind.timeout);
      expect(t.repo.purchaseCalls, 1);
      expect(t.repo.entitlementCalls, greaterThan(calls));
      expect(t.c.read(kdEntitlementProvider).purchasing, isFalse);
    });
  });

  group('lưu sổ quẻ', () {
    test('lưu rồi cập nhật cùng một id khi có bài luận mới', () async {
      final t = await _make(user: _user('u1'));
      await t.c.read(kdEntitlementProvider.notifier).refresh();
      expect(await t.c.read(kdSaveProvider.notifier).save(), isTrue);
      expect(t.c.read(kdSaveProvider).phase, KdSavePhase.saved);
      expect(t.repo.saveRequests.single.interpretation, isNull);

      await t.c.read(kdInterpretProvider.notifier).run();
      expect(
        t.c
            .read(kdSaveProvider)
            .needsUpdate(
              hasInterpretation: t.c.read(kdInterpretProvider).hasText,
            ),
        isTrue,
      );
      expect(await t.c.read(kdSaveProvider.notifier).save(), isTrue);
      expect(t.repo.saveRequests, hasLength(2));
      expect(t.repo.saveRequests.last.id, 'saved-1');
      expect(t.repo.saveRequests.last.interpretation, isNotEmpty);
    });

    test('khách hoặc câu hỏi không hợp lệ: không lưu', () async {
      final guest = await _make();
      expect(await guest.c.read(kdSaveProvider.notifier).save(), isFalse);
      final short = await _make(user: _user('u1'), question: 'ab');
      expect(await short.c.read(kdSaveProvider.notifier).save(), isFalse);
      expect(guest.repo.saveRequests, isEmpty);
      expect(short.repo.saveRequests, isEmpty);
    });

    test('lỗi mạng: báo lỗi, chưa coi là đã lưu, bấm lại được', () async {
      final t = await _make(user: _user('u1'));
      t.repo.saveError = KdException.of(KdErrorKind.offline);
      expect(await t.c.read(kdSaveProvider.notifier).save(), isFalse);
      expect(t.c.read(kdSaveProvider).phase, KdSavePhase.failed);
      t.repo.saveError = null;
      expect(await t.c.read(kdSaveProvider.notifier).save(), isTrue);
    });
  });

  group('lá quẻ và tài khoản', () {
    test('khách đăng nhập: giữ lá quẻ đang xem', () async {
      final t = await _make();
      t.auth.signIn(_user('u1'));
      await Future<void>.delayed(Duration.zero);
      expect(t.c.read(kdResultProvider), isNotNull);
      expect(t.c.read(kdResultProvider)!.question, _question);
    });

    test('đăng xuất hoặc đổi tài khoản: bỏ lá quẻ', () async {
      final out = await _make(user: _user('u1'));
      out.auth.signOut();
      await Future<void>.delayed(Duration.zero);
      expect(out.c.read(kdResultProvider), isNull);

      final swap = await _make(user: _user('u1'));
      swap.auth.signIn(_user('u2'));
      await Future<void>.delayed(Duration.zero);
      expect(swap.c.read(kdResultProvider), isNull);
    });
  });
}
