import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kinh_dich_repository.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast_request.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_error.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_cast_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_result_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/state/kd_cast_state.dart';

import 'kd_cast_flow_fakes.dart';

final _clock = DateTime(2026, 3, 1, 9, 30);

/// Với `ScriptedRandom`, `nextInt` luôn là 0: mỗi lần biến của cỏ thi chia
/// đống trái 1 cọng → bỏ 5, 4, 4 → còn 36 cọng → hào 9 (lão dương).
({ProviderContainer c, FakeKdRepo repo}) _make() {
  final repo = FakeKdRepo();
  final c = ProviderContainer(
    overrides: [
      kinhDichRepositoryProvider.overrideWithValue(repo),
      kdRandomProvider.overrideWithValue(
        ScriptedRandom(const [true, true, false]), // Dương Dương Âm = 8
      ),
      kdClockProvider.overrideWithValue(() => _clock),
    ],
  );
  addTearDown(c.dispose);
  c.listen(kdCastProvider, (_, _) {});
  c.listen(kdResultProvider, (_, _) {});
  return (c: c, repo: repo);
}

KdCastController _ctl(ProviderContainer c) => c.read(kdCastProvider.notifier);
KdCastState _s(ProviderContainer c) => c.read(kdCastProvider);

void main() {
  group('đổi cách gieo', () {
    test('mỗi cách giữ nháp riêng', () {
      final t = _make();
      final c = _ctl(t.c);
      c.toss();
      c.land();
      expect(_s(t.c).lines, [8]);

      c.setMode(KdCastMode.yarrow);
      expect(_s(t.c).lines, isEmpty);
      expect(c.drawYarrow(), isNotNull);
      c.land();
      expect(_s(t.c).lines, [9]);

      c.setMode(KdCastMode.coins);
      expect(_s(t.c).lines, [8], reason: 'nháp đồng xu còn nguyên');
      c.setMode(KdCastMode.yarrow);
      expect(_s(t.c).lines, [9]);
    });

    test('đang chạy thì không đổi cách gieo', () {
      final t = _make();
      final c = _ctl(t.c);
      c.toss();
      c.setMode(KdCastMode.yarrow);
      expect(_s(t.c).mode, KdCastMode.coins);
      c.land();
      c.setMode(KdCastMode.yarrow);
      expect(_s(t.c).mode, KdCastMode.yarrow);
    });

    test('tung đồng xu chỉ ở cách 3 đồng xu, rút cỏ thi chỉ ở cách cỏ thi', () {
      final t = _make();
      final c = _ctl(t.c);
      expect(c.drawYarrow(), isNull);
      c.setMode(KdCastMode.yarrow);
      expect(c.toss(), isNull);
      c.setMode(KdCastMode.maiHoa);
      expect(c.toss(), isNull);
      expect(c.drawYarrow(), isNull);
      c.quickFill();
      expect(_s(t.c).lines, isEmpty);
    });

    test('đặt lại giữ nháp cách khác; "làm mới hẳn" xóa tất cả', () {
      final t = _make();
      final c = _ctl(t.c);
      c.setQuestion('Việc nhà');
      c.quickFill();
      c.setMode(KdCastMode.yarrow);
      c.quickFill();
      c.setNumber(0, '18');
      c.reset();
      expect(_s(t.c).lines, isEmpty, reason: 'nháp cỏ thi bị bỏ');
      expect(_s(t.c).question, 'Việc nhà');
      expect(_s(t.c).numbers[0], '18');
      c.setMode(KdCastMode.coins);
      expect(_s(t.c).lines, hasLength(6), reason: 'nháp đồng xu còn');
      c.reset(keepQuestion: false);
      expect(_s(t.c).question, isEmpty);
      expect(_s(t.c).coinLines, isEmpty);
      expect(_s(t.c).numbers, ['', '', '']);
      expect(_s(t.c).mode, KdCastMode.coins);
    });
  });

  group('cỏ thi', () {
    test('rút từng hào: giữ phép tính ba lần biến, hào chỉ ghi khi land', () {
      final t = _make();
      final c = _ctl(t.c);
      c.setMode(KdCastMode.yarrow);
      final draw = c.drawYarrow()!;
      expect(draw.value, 9);
      expect(_s(t.c).lines, isEmpty);
      expect(_s(t.c).rolling, isTrue);
      expect(c.drawYarrow(), isNull, reason: 'đang rút thì không rút thêm');
      c.land();
      c.land();
      expect(_s(t.c).lines, [9], reason: 'land hai lần chỉ ghi một hào');
    });

    test(
      'gieo nhanh đủ 6 hào rồi lập quẻ: một lệnh cast, chế độ 18 bước',
      () async {
        final t = _make();
        final c = _ctl(t.c);
        c.setMode(KdCastMode.yarrow);
        c.quickFill();
        expect(_s(t.c).isComplete, isTrue);
        expect(await c.submit(), isTrue);
        final r = t.repo.castRequests.single;
        expect(r.method, KdMethod.yarrowStalks);
        expect(r.lines, [9, 9, 9, 9, 9, 9]);
        expect(r.mode, '18_steps');
        expect(r.toJson()['method'], 'yarrow_stalks');
        expect(
          t.c.read(kdResultProvider)?.request?.method,
          KdMethod.yarrowStalks,
        );
      },
    );

    test('chưa đủ 6 hào thì không lập quẻ', () async {
      final t = _make();
      final c = _ctl(t.c);
      c.setMode(KdCastMode.yarrow);
      c.drawYarrow();
      c.land();
      expect(await c.submit(), isFalse);
      expect(t.repo.castRequests, isEmpty);
    });
  });

  group('Mai Hoa', () {
    test('theo giờ: lập ngay, không cần hào, gửi đúng thời điểm bấm', () async {
      final t = _make();
      final c = _ctl(t.c);
      c.setMode(KdCastMode.maiHoa);
      expect(_s(t.c).canSubmit, isTrue);
      expect(await c.submit(), isTrue);
      final r = t.repo.castRequests.single;
      expect(r.method, KdMethod.maiHoaTime);
      expect(r.lines, isNull);
      expect(r.timestamp, _clock);
    });

    test('theo số: hai số đầu bắt buộc, dương và là số nguyên', () async {
      final t = _make();
      final c = _ctl(t.c);
      c.setMode(KdCastMode.maiHoa);
      c.setMaiHoaKind(KdMaiHoaKind.numbers);
      expect(_s(t.c).canSubmit, isFalse);
      expect(await c.submit(), isFalse);

      for (final bad in [
        ['18', ''],
        ['', '26'],
        ['0', '26'],
        ['18', '0'],
        ['abc', '26'],
        ['-3', '26'],
      ]) {
        c.setNumber(0, bad[0]);
        c.setNumber(1, bad[1]);
        expect(_s(t.c).canSubmit, isFalse, reason: '$bad');
      }
      expect(t.repo.castRequests, isEmpty);

      c.setNumber(0, '18');
      c.setNumber(1, '26');
      expect(_s(t.c).canSubmit, isTrue);
      c.setNumber(2, 'x');
      expect(_s(t.c).canSubmit, isFalse, reason: 'số thứ ba sai thì không gửi');
      c.setNumber(2, '0');
      expect(_s(t.c).canSubmit, isFalse);
      c.setNumber(2, '');
      expect(_s(t.c).canSubmit, isTrue, reason: 'số thứ ba để trống được');
    });

    test('theo số: gửi hai số, hoặc ba số khi có số thứ ba', () async {
      final t = _make();
      final c = _ctl(t.c);
      c.setMode(KdCastMode.maiHoa);
      c.setMaiHoaKind(KdMaiHoaKind.numbers);
      c.setNumber(0, ' 18 ');
      c.setNumber(1, '26');
      expect(await c.submit(), isTrue);
      var r = t.repo.castRequests.single;
      expect(r.method, KdMethod.maiHoaNumbers);
      expect([r.firstNumber, r.secondNumber, r.thirdNumber], [18, 26, null]);
      expect(r.toJson().containsKey('thirdNumber'), isFalse);

      c.setNumber(2, '5');
      expect(await c.submit(), isTrue);
      r = t.repo.castRequests.last;
      expect(r.thirdNumber, 5);
      expect(r.toJson()['thirdNumber'], 5);
      expect(r.toJson()['method'], 'mai_hoa_numbers');
    });

    test('bấm lập quẻ hai lần liền chỉ gửi một lệnh', () async {
      final t = _make();
      final gate = Completer<void>();
      t.repo.castGate = gate.future;
      final c = _ctl(t.c);
      c.setMode(KdCastMode.maiHoa);
      final first = c.submit();
      expect(await c.submit(), isFalse);
      gate.complete();
      expect(await first, isTrue);
      expect(t.repo.castRequests, hasLength(1));
    });

    test('lỗi mạng: giữ nguyên các số, báo lỗi, thử lại được', () async {
      final t = _make();
      final c = _ctl(t.c);
      c.setMode(KdCastMode.maiHoa);
      c.setMaiHoaKind(KdMaiHoaKind.numbers);
      c.setNumber(0, '18');
      c.setNumber(1, '26');
      t.repo.castError = KdException.of(KdErrorKind.offline);
      expect(await c.submit(), isFalse);
      expect(_s(t.c).error, isNotNull);
      expect(_s(t.c).numbers.take(2), ['18', '26']);
      t.repo.castError = null;
      expect(await c.submit(), isTrue);
      expect(_s(t.c).error, isNull);
    });
  });
}
