import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kinh_dich_repository.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_error.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_interpretation.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_journal_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/state/kd_journal_state.dart';

import 'kd_cast_flow_fakes.dart';

AuthUser _user(String id) => AuthUser(
  id: id,
  email: 'a@example.com',
  fullName: 'A',
  coinBalance: 0,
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

Future<void> _tick() => Future<void>.delayed(Duration.zero);

Future<({ProviderContainer c, FakeKdRepo repo, _Auth auth})> _make({
  AuthUser? user,
  int count = 3,
  void Function(FakeKdRepo repo)? setup,
}) async {
  final repo = FakeKdRepo();
  for (var i = 1; i <= count; i++) {
    repo.journal.add(
      fakeReading(
        'r$i',
        question: 'Câu hỏi số $i?',
        domain: i.isEven ? KdDomain.taiLoc : KdDomain.congDanh,
      ),
    );
  }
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
  c.listen(kdJournalProvider, (_, _) {});
  await c.read(authControllerProvider.future);
  await _tick();
  await _tick();
  return (c: c, repo: repo, auth: auth);
}

KdJournalState _s(ProviderContainer c) => c.read(kdJournalProvider);
KdJournalController _n(ProviderContainer c) =>
    c.read(kdJournalProvider.notifier);

void main() {
  group('tải sổ', () {
    test('khách: không gọi máy chủ', () async {
      final t = await _make();
      expect(t.repo.readingsCalls, isEmpty);
      expect(_s(t.c).items, isEmpty);
      expect(_s(t.c).phase, KdJournalPhase.idle);
    });

    test('đã đăng nhập: tự tải trang đầu, một lần', () async {
      final t = await _make(user: _user('u1'));
      expect(t.repo.readingsCalls, hasLength(1));
      expect(_s(t.c).items.map((r) => r.id), ['r1', 'r2', 'r3']);
      expect(_s(t.c).totalAll, 3);
      expect(_s(t.c).countsByDomain, {'cong_danh': 2, 'tai_loc': 1});
      await _n(t.c).ensureLoaded();
      expect(
        t.repo.readingsCalls,
        hasLength(1),
        reason: 'đã có thì không tải lại',
      );
    });

    test('sổ trống khác với bộ lọc không khớp', () async {
      final empty = await _make(user: _user('u1'), count: 0);
      expect(_s(empty.c).isJournalEmpty, isTrue);

      final t = await _make(user: _user('u1'));
      _n(t.c).setQuery('không có quẻ nào như vậy');
      await _tick();
      expect(_s(t.c).items, isEmpty);
      expect(
        _s(t.c).isJournalEmpty,
        isFalse,
        reason: 'sổ có quẻ, chỉ là lọc không ra',
      );
    });

    test('lỗi mạng lần đầu: báo lỗi, tải lại được', () async {
      final t = await _make(
        user: _user('u1'),
        setup: (r) => r.readingsError = KdException.of(KdErrorKind.offline),
      );
      expect(_s(t.c).phase, KdJournalPhase.error);
      expect(_s(t.c).error?.kind, KdErrorKind.offline);
      t.repo.readingsError = null;
      await _n(t.c).load();
      expect(_s(t.c).phase, KdJournalPhase.ready);
      expect(_s(t.c).items, hasLength(3));
      expect(_s(t.c).error, isNull);
    });

    test('tải lại bị lỗi: giữ danh sách cũ trên màn hình', () async {
      final t = await _make(user: _user('u1'));
      t.repo.readingsError = KdException.of(KdErrorKind.timeout);
      await _n(t.c).load();
      expect(_s(t.c).items, hasLength(3));
      expect(_s(t.c).phase, KdJournalPhase.ready);
      expect(_s(t.c).error?.kind, KdErrorKind.timeout);
    });
  });

  group('phân trang', () {
    test('cuộn tới cuối: tải trang kế, không trùng, dừng khi hết', () async {
      final t = await _make(user: _user('u1'), count: 45);
      expect(_s(t.c).items, hasLength(20));
      expect(_s(t.c).hasMore, isTrue);
      await _n(t.c).loadMore();
      expect(_s(t.c).items, hasLength(40));
      await _n(t.c).loadMore();
      expect(_s(t.c).items, hasLength(45));
      expect(_s(t.c).hasMore, isFalse);
      expect({for (final r in _s(t.c).items) r.id}, hasLength(45));
      final calls = t.repo.readingsCalls.length;
      await _n(t.c).loadMore();
      expect(
        t.repo.readingsCalls,
        hasLength(calls),
        reason: 'hết trang thì không gọi',
      );
    });

    test('gọi tải thêm liên tiếp: chỉ một yêu cầu', () async {
      final t = await _make(user: _user('u1'), count: 45);
      final gate = Completer<void>();
      t.repo.readingsGate = gate.future;
      final before = t.repo.readingsCalls.length;
      final a = _n(t.c).loadMore();
      final b = _n(t.c).loadMore();
      gate.complete();
      await Future.wait([a, b]);
      expect(t.repo.readingsCalls.length - before, 1);
      expect(_s(t.c).items, hasLength(40));
    });

    test('tải thêm lỗi: giữ trang đã có, báo lỗi, không tự lặp', () async {
      final t = await _make(user: _user('u1'), count: 45);
      t.repo.readingsError = KdException.of(KdErrorKind.offline);
      await _n(t.c).loadMore();
      expect(_s(t.c).items, hasLength(20));
      expect(_s(t.c).loadingMore, isFalse);
      expect(_s(t.c).error, isNotNull);
    });
  });

  group('lọc và tìm', () {
    test(
      'chọn lĩnh vực: gọi lại với bộ lọc, các chip không biến mất',
      () async {
        final t = await _make(user: _user('u1'), count: 4);
        _n(t.c).setDomain('tai_loc');
        await _tick();
        expect(t.repo.readingsCalls.last.domain, 'tai_loc');
        expect(_s(t.c).items.map((r) => r.id), ['r2', 'r4']);
        expect(_s(t.c).total, 2);
        expect(_s(t.c).totalAll, 4);
        expect(_s(t.c).countsByDomain, {
          'cong_danh': 2,
          'tai_loc': 2,
        }, reason: 'bộ đếm lấy lúc chưa lọc');
        _n(t.c).setDomain(null);
        await _tick();
        expect(_s(t.c).items, hasLength(4));
      },
    );

    test('tìm theo từ khóa gửi lên máy chủ (đã cắt khoảng trắng)', () async {
      final t = await _make(user: _user('u1'));
      _n(t.c).setQuery('  số 2  ');
      await _tick();
      expect(t.repo.readingsCalls.last.query, 'số 2');
      expect(_s(t.c).items.map((r) => r.id), ['r2']);
    });

    test('đặt lại cùng bộ lọc: không gọi thừa', () async {
      final t = await _make(user: _user('u1'));
      final before = t.repo.readingsCalls.length;
      _n(t.c).setDomain(null);
      _n(t.c).setQuery('');
      await _tick();
      expect(t.repo.readingsCalls, hasLength(before));
    });

    test('rời tab: bỏ bộ lọc để kho thấy đủ sổ', () async {
      final t = await _make(user: _user('u1'));
      _n(t.c).setQuery('số 1');
      await _tick();
      expect(_s(t.c).items, hasLength(1));
      _n(t.c).resetFilter();
      await _tick();
      expect(_s(t.c).filter.isEmpty, isTrue);
      expect(_s(t.c).items, hasLength(3));
    });
  });

  group('xóa', () {
    test('máy chủ xác nhận rồi mới bỏ khỏi danh sách', () async {
      final t = await _make(user: _user('u1'));
      final gate = Completer<void>();
      final future = _n(t.c).delete('r2');
      expect(_s(t.c).deletingIds, {'r2'});
      expect(
        _s(t.c).items,
        hasLength(3),
        reason: 'chưa xác nhận thì còn nguyên',
      );
      gate.complete();
      expect(await future, isNull);
      await _tick();
      expect(t.repo.deletedIds, ['r2']);
      expect(_s(t.c).items.map((r) => r.id), ['r1', 'r3']);
      expect(_s(t.c).deletingIds, isEmpty);
      expect(_s(t.c).totalAll, 2);
    });

    test('xóa lỗi: giữ nguyên quẻ, trả lỗi để báo', () async {
      final t = await _make(user: _user('u1'));
      t.repo.deleteError = KdException.of(KdErrorKind.offline);
      final error = await _n(t.c).delete('r1');
      expect(error?.kind, KdErrorKind.offline);
      expect(_s(t.c).items, hasLength(3));
      expect(_s(t.c).deletingIds, isEmpty);
    });

    test(
      'quẻ đã không còn trên máy chủ: coi như xóa xong và làm mới',
      () async {
        final t = await _make(user: _user('u1'));
        t.repo.deleteError = KdException.of(KdErrorKind.notFound);
        t.repo.journal.removeWhere((r) => r.id == 'r1');
        expect(await _n(t.c).delete('r1'), isNull);
        await _tick();
        expect(_s(t.c).items.map((r) => r.id), ['r2', 'r3']);
      },
    );

    test('bấm xóa hai lần: một yêu cầu', () async {
      final t = await _make(user: _user('u1'));
      final a = _n(t.c).delete('r1');
      final b = _n(t.c).delete('r1');
      await Future.wait([a, b]);
      expect(t.repo.deletedIds, ['r1']);
    });
  });

  group('tài khoản', () {
    test('đăng xuất hoặc đổi tài khoản: bỏ sạch quẻ của người trước', () async {
      final t = await _make(user: _user('u1'));
      expect(_s(t.c).items, isNotEmpty);
      t.auth.signOut();
      await _tick();
      expect(_s(t.c).items, isEmpty);
      expect(_s(t.c).phase, KdJournalPhase.idle);

      t.auth.signIn(_user('u2'));
      await _tick();
      await _tick();
      expect(_s(t.c).items, isNotEmpty);
    });

    test(
      'lưu xong: danh sách đã tải được làm mới; chưa tải thì thôi',
      () async {
        final t = await _make(user: _user('u1'));
        t.repo.journal.insert(0, fakeReading('new', question: 'Quẻ mới lưu?'));
        _n(t.c).markStale();
        await _tick();
        expect(_s(t.c).items.first.id, 'new');

        final guest = await _make();
        _n(guest.c).markStale();
        await _tick();
        expect(guest.repo.readingsCalls, isEmpty);
      },
    );
  });
}
