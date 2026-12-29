import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kinh_dich_repository.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_error.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_cast_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_result_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/state/kd_cast_state.dart';

import 'kd_cast_flow_fakes.dart';

class _Auth extends AuthController {
  _Auth(this.user);
  final AuthUser? user;

  @override
  Future<AuthSession?> build() async =>
      user == null ? null : AuthSession(token: 't', user: user!);

  void signOut() => state = const AsyncData(null);
}

AuthUser _user(String id) => AuthUser(
  id: id,
  email: 'a@example.com',
  fullName: 'A',
  coinBalance: 0,
  isPremium: false,
  role: 'member',
  authProvider: 'credentials',
);

final _clock = DateTime(2026, 3, 1, 9, 30);

({ProviderContainer c, FakeKdRepo repo}) _make({
  List<bool> faces = const [true, true, false], // Dương Dương Âm = 8
  AuthUser? user,
}) {
  final repo = FakeKdRepo();
  final c = ProviderContainer(
    overrides: [
      kinhDichRepositoryProvider.overrideWithValue(repo),
      kdRandomProvider.overrideWithValue(ScriptedRandom(faces)),
      kdClockProvider.overrideWithValue(() => _clock),
      authControllerProvider.overrideWith(() => _Auth(user)),
    ],
  );
  addTearDown(c.dispose);
  // autoDispose: giữ sống suốt test.
  c.listen(kdCastProvider, (_, _) {});
  c.listen(kdResultProvider, (_, _) {});
  return (c: c, repo: repo);
}

KdCastController _ctl(ProviderContainer c) => c.read(kdCastProvider.notifier);
KdCastState _s(ProviderContainer c) => c.read(kdCastProvider);

void main() {
  test('tung rồi rơi: hào chỉ được ghi khi đồng xu rơi xuống', () {
    final t = _make();
    final toss = _ctl(t.c).toss();
    expect(toss?.value, 8);
    expect(_s(t.c).rolling, isTrue);
    expect(_s(t.c).lines, isEmpty, reason: 'đang xoay, chưa ghi hào');
    _ctl(t.c).land();
    expect(_s(t.c).lines, [8]);
    expect(_s(t.c).rolling, isFalse);
    expect(_s(t.c).nextLine, 2);
  });

  test('đang xoay thì không tung thêm; rơi hai lần chỉ ghi một hào', () {
    final t = _make();
    _ctl(t.c).toss();
    expect(_ctl(t.c).toss(), isNull);
    _ctl(t.c).land();
    _ctl(t.c).land();
    expect(_s(t.c).lines, hasLength(1));
  });

  test('đủ 6 hào thì ghi giờ gieo và không tung thêm', () {
    final t = _make();
    for (var i = 0; i < 6; i++) {
      expect(_s(t.c).castAt, isNull);
      _ctl(t.c).toss();
      _ctl(t.c).land();
    }
    expect(_s(t.c).isComplete, isTrue);
    expect(_s(t.c).castAt, _clock);
    expect(_s(t.c).canToss, isFalse);
    expect(_ctl(t.c).toss(), isNull);
    expect(_s(t.c).request?.lines, List.filled(6, 8));
    expect(_s(t.c).request?.timestamp, _clock);
  });

  test('gieo nhanh: tung nốt các hào còn lại', () {
    final t = _make(faces: [true, false, false]); // 7
    _ctl(t.c).toss();
    _ctl(t.c).land();
    _ctl(t.c).quickFill();
    expect(_s(t.c).lines, List.filled(6, 7));
    expect(_s(t.c).isComplete, isTrue);
    expect(_s(t.c).castAt, _clock);
    expect(_s(t.c).rolling, isFalse);
  });

  test('không gieo nhanh khi đang xoay', () {
    final t = _make();
    _ctl(t.c).toss();
    _ctl(t.c).quickFill();
    expect(_s(t.c).lines, isEmpty);
  });

  test('reset: xóa hào, giữ hoặc xóa câu hỏi', () {
    final t = _make();
    _ctl(t.c).setQuestion('Có nên đổi việc?');
    _ctl(t.c).quickFill();
    _ctl(t.c).reset();
    expect(_s(t.c).lines, isEmpty);
    expect(_s(t.c).question, 'Có nên đổi việc?');
    _ctl(t.c).reset(keepQuestion: false);
    expect(_s(t.c).question, isEmpty);
  });

  test(
    'lập quẻ: gửi đúng 6 hào + giờ gieo, lá quẻ vào kdResultProvider',
    () async {
      final t = _make(faces: [true, false, false]); // 7
      _ctl(t.c).setQuestion('  Có nên đổi việc?  ');
      _ctl(t.c).quickFill();
      expect(await _ctl(t.c).submit(), isTrue);
      expect(t.repo.castRequests, hasLength(1));
      expect(t.repo.castRequests.single.lines, List.filled(6, 7));
      expect(t.repo.castRequests.single.timestamp, _clock);
      final result = t.c.read(kdResultProvider);
      expect(result?.cast.ben.id, 14);
      expect(result?.question, 'Có nên đổi việc?');
      expect(result?.request?.lines, List.filled(6, 7));
      expect(_s(t.c).casting, isFalse);
    },
  );

  test('chưa đủ 6 hào thì không gọi máy chủ', () async {
    final t = _make();
    _ctl(t.c).toss();
    _ctl(t.c).land();
    expect(await _ctl(t.c).submit(), isFalse);
    expect(t.repo.castRequests, isEmpty);
  });

  test('bấm đúp lúc đang lập quẻ chỉ gọi máy chủ một lần', () async {
    final t = _make();
    final gate = Completer<void>();
    t.repo.castGate = gate.future;
    _ctl(t.c).quickFill();
    final first = _ctl(t.c).submit();
    expect(_s(t.c).casting, isTrue);
    expect(await _ctl(t.c).submit(), isFalse);
    gate.complete();
    expect(await first, isTrue);
    expect(t.repo.castRequests, hasLength(1));
  });

  test('lỗi mạng: giữ nguyên 6 hào, báo lỗi, thử lại được', () async {
    final t = _make();
    _ctl(t.c).quickFill();
    t.repo.castError = KdException.of(KdErrorKind.offline);
    expect(await _ctl(t.c).submit(), isFalse);
    expect(_s(t.c).error?.kind, KdErrorKind.offline);
    expect(_s(t.c).lines, hasLength(6));
    expect(_s(t.c).casting, isFalse);
    expect(t.c.read(kdResultProvider), isNull);
    t.repo.castError = null;
    expect(await _ctl(t.c).submit(), isTrue);
    expect(_s(t.c).error, isNull);
  });

  test('đổi tài khoản thì xóa nháp và lá quẻ đang xem', () async {
    final repo = FakeKdRepo();
    final c = ProviderContainer(
      overrides: [
        kinhDichRepositoryProvider.overrideWithValue(repo),
        kdRandomProvider.overrideWithValue(ScriptedRandom([true])),
        authControllerProvider.overrideWith(() => _Auth(_user('u1'))),
      ],
    );
    addTearDown(c.dispose);
    c.listen(kdCastProvider, (_, _) {});
    c.listen(kdResultProvider, (_, _) {});
    await c.read(authControllerProvider.future);
    _ctl(c).setQuestion('Riêng tư');
    _ctl(c).quickFill();
    await _ctl(c).submit();
    expect(c.read(kdResultProvider), isNotNull);
    (c.read(authControllerProvider.notifier) as _Auth).signOut();
    await Future<void>.delayed(Duration.zero);
    expect(c.read(kdResultProvider), isNull);
    expect(_s(c).question, isEmpty);
    expect(_s(c).lines, isEmpty);
  });
}
