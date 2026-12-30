import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/birth/birth_profile.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/phong_thuy/data/phong_thuy_repository.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_error.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_request.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_analysis_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_hub_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/state/pt_analysis_state.dart';
import 'package:tuvicuatoi/features/phong_thuy/state/pt_profile_state.dart';

import 'pt_fake_repository.dart';

// Mọi dữ liệu là mẫu cố định (sinh 1995-01-15), không phải của người dùng thật.

class _Auth extends AuthController {
  _Auth(this.user);
  final AuthUser? user;

  @override
  Future<AuthSession?> build() async =>
      user == null ? null : AuthSession(token: 't', user: user!);
}

AuthUser _user({String? birthDate, String? gender}) => AuthUser(
  id: 'u1',
  email: 'a@example.com',
  fullName: 'Mẫu',
  coinBalance: 0,
  isPremium: false,
  role: 'member',
  authProvider: 'credentials',
  birthDate: birthDate,
  gender: gender,
);

Future<void> _settle() async {
  for (var i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

(ProviderContainer, FakePtRepository) _make({
  AuthUser? user,
  Duration debounce = Duration.zero,
}) {
  final repo = FakePtRepository();
  final c = ProviderContainer(
    overrides: [
      authControllerProvider.overrideWith(() => _Auth(user)),
      phongThuyRepositoryProvider.overrideWithValue(repo),
      ptAnalyzeDebounceProvider.overrideWithValue(debounce),
    ],
  );
  addTearDown(c.dispose);
  return (c, repo);
}

void main() {
  group('Hồ sơ ngôi nhà', () {
    test('mặc định theo năm hiện tại, chưa có gia chủ', () {
      final p = PtHouseProfile.initial(DateTime(2026, 12, 30));
      expect(p.buildYear, 2021);
      expect(p.annualYear, 2026);
      expect(p.hasOwner, isFalse);
      expect(p.ownerIncomplete, isFalse);
      expect(p.van, 8);
    });

    test('khoảng năm hợp lệ theo máy chủ', () {
      expect(PtHouseProfile.validBuildYear(1864), isTrue);
      expect(PtHouseProfile.validBuildYear(1863), isFalse);
      expect(PtHouseProfile.validBuildYear(2083), isTrue);
      expect(PtHouseProfile.validBuildYear(2084), isFalse);
      expect(PtHouseProfile.validAnnualYear(1900), isTrue);
      expect(PtHouseProfile.validAnnualYear(2199), isTrue);
      expect(PtHouseProfile.validAnnualYear(2200), isFalse);
    });

    test('toRequest: chỉ gửi ngày sinh khi có cả giới tính; Thế Quái ép', () {
      var p = PtHouseProfile.initial(DateTime(2026, 1, 1));
      p = p.withOwner(birth: const BirthDate(day: 15, month: 1, year: 1995));
      expect(p.ownerIncomplete, isTrue);
      expect(p.toRequest(90).toJson().containsKey('birthDate'), isFalse);
      p = p.withOwner(
        birth: const BirthDate(day: 15, month: 1, year: 1995),
        gender: PtGender.nam,
      );
      final json = p
          .copyWith(chart: PtChartChoice.theQuai)
          .toRequest(90)
          .toJson();
      expect(json['birthDate'], '1995-01-15');
      expect(json['gender'], 'nam');
      expect(json['forceTheQuai'], true);
      expect(p.toRequest(90).toJson().containsKey('forceTheQuai'), isFalse);
      expect(
        p
            .copyWith(chart: PtChartChoice.haQuai)
            .toRequest(90)
            .toJson()['forceTheQuai'],
        false,
      );
    });
  });

  group('Điền sẵn từ hồ sơ tài khoản', () {
    test('có đủ ngày sinh và giới tính thì điền', () async {
      final (c, _) = _make(
        user: _user(birthDate: '1995-01-15', gender: 'Nam'),
      );
      c.listen(ptProfileProvider, (_, _) {});
      await c.read(authControllerProvider.future);
      await _settle();
      final p = c.read(ptProfileProvider);
      expect(p.birth, const BirthDate(day: 15, month: 1, year: 1995));
      expect(p.gender, PtGender.nam);
    });

    test('nữ được đổi sang "nu"', () async {
      final (c, _) = _make(
        user: _user(birthDate: '1995-01-15', gender: 'Nữ'),
      );
      c.listen(ptProfileProvider, (_, _) {});
      await c.read(authControllerProvider.future);
      await _settle();
      expect(c.read(ptProfileProvider).gender, PtGender.nu);
    });

    test('thiếu giới tính thì không điền nửa chừng', () async {
      final (c, _) = _make(user: _user(birthDate: '1995-01-15'));
      c.listen(ptProfileProvider, (_, _) {});
      await c.read(authControllerProvider.future);
      await _settle();
      expect(c.read(ptProfileProvider).birth, isNull);
    });

    test('người dùng đã tự nhập thì đăng nhập sau không ghi đè', () async {
      final (c, _) = _make(
        user: _user(birthDate: '1995-01-15', gender: 'Nam'),
      );
      c.listen(ptProfileProvider, (_, _) {});
      c.read(ptProfileProvider.notifier).setGender(PtGender.nu);
      await c.read(authControllerProvider.future);
      await _settle();
      expect(c.read(ptProfileProvider).gender, PtGender.nu);
      expect(c.read(ptProfileProvider).birth, isNull);
    });

    test('khách: không có gia chủ', () async {
      final (c, _) = _make();
      c.listen(ptProfileProvider, (_, _) {});
      await c.read(authControllerProvider.future);
      expect(c.read(ptProfileProvider).hasOwner, isFalse);
    });

    test('năm ngoài khoảng bị bỏ qua', () {
      final (c, _) = _make();
      c.listen(ptProfileProvider, (_, _) {});
      final n = c.read(ptProfileProvider.notifier);
      final before = c.read(ptProfileProvider);
      n.setBuildYear(1800);
      n.setAnnualYear(3000);
      expect(c.read(ptProfileProvider), before);
      n.setBuildYear(2000);
      expect(c.read(ptProfileProvider).buildYear, 2000);
    });
  });

  group('Gọi analyze', () {
    test(
      'mở trang: gọi một lần với số đo mặc định 180° rồi có kết quả',
      () async {
        final (c, repo) = _make();
        c.listen(ptAnalysisProvider, (_, _) {});
        await _settle();
        expect(repo.calls, 1);
        expect(repo.requests.single.facingDeg, 180);
        final s = c.read(ptAnalysisProvider);
        expect(s.status, PtAnalysisStatus.ready);
        expect(s.analysis!.scores.total, 76);
      },
    );

    test(
      'đổi số đo gọi lại với số đo mới; cùng giá trị thì không gọi',
      () async {
        final (c, repo) = _make();
        c.listen(ptAnalysisProvider, (_, _) {});
        await _settle();
        c.read(ptMeasureProvider.notifier).setFacing(90);
        await _settle();
        expect(repo.calls, 2);
        expect(repo.requests.last.facingDeg, 90);
        c.read(ptMeasureProvider.notifier).setFacing(90);
        c
            .read(ptProfileProvider.notifier)
            .setBuildYear(c.read(ptProfileProvider).buildYear);
        await _settle();
        expect(repo.calls, 2, reason: 'không đổi gì thì khỏi gọi');
      },
    );

    test(
      'đổi hồ sơ: năm xem, ngày sinh + giới tính, chế độ tinh bàn',
      () async {
        final (c, repo) = _make();
        c.listen(ptAnalysisProvider, (_, _) {});
        await _settle();
        final p = c.read(ptProfileProvider.notifier);
        p.setAnnualYear(2030);
        await _settle();
        expect(repo.requests.last.annualYear, 2030);
        p.setBirth(const BirthDate(day: 15, month: 1, year: 1995));
        await _settle();
        expect(
          repo.requests.last.birthDateText,
          isNull,
          reason: 'thiếu giới tính',
        );
        p.setGender(PtGender.nam);
        await _settle();
        expect(repo.requests.last.birthDateText, '1995-01-15');
        p.setChart(PtChartChoice.theQuai);
        await _settle();
        expect(repo.requests.last.forceTheQuai, true);
      },
    );

    test('kéo dồn dập chỉ gọi một lần với số đo cuối (gộp)', () async {
      final (c, repo) = _make(debounce: const Duration(milliseconds: 40));
      c.listen(ptAnalysisProvider, (_, _) {});
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final calls0 = repo.calls;
      final m = c.read(ptMeasureProvider.notifier);
      for (final d in [10.0, 20.0, 30.0, 40.0]) {
        m.setFacing(d);
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(repo.calls - calls0, 1);
      expect(repo.requests.last.facingDeg, 40);
    });

    test('kết quả đến muộn của số đo cũ bị bỏ', () async {
      final (c, repo) = _make();
      repo.gate = Completer<void>();
      c.listen(ptAnalysisProvider, (_, _) {});
      await _settle();
      expect(c.read(ptAnalysisProvider).isLoading, isTrue);
      c.read(ptMeasureProvider.notifier).setFacing(45);
      await _settle();
      expect(repo.calls, 2);
      repo.gate!.complete();
      await _settle();
      final s = c.read(ptAnalysisProvider);
      expect(s.status, PtAnalysisStatus.ready);
      expect(s.request!.facingDeg, 45);
    });

    test('đang tính lại vẫn giữ kết quả cũ', () async {
      final (c, repo) = _make();
      c.listen(ptAnalysisProvider, (_, _) {});
      await _settle();
      repo.gate = Completer<void>();
      c.read(ptMeasureProvider.notifier).setFacing(120);
      await _settle();
      final s = c.read(ptAnalysisProvider);
      expect(s.isLoading, isTrue);
      expect(s.analysis, isNotNull);
      repo.gate!.complete();
      await _settle();
    });

    test('lỗi: bỏ kết quả cũ, báo lỗi; Thử lại thành công', () async {
      final (c, repo) = _make();
      repo.failures = 1;
      c.listen(ptAnalysisProvider, (_, _) {});
      await _settle();
      var s = c.read(ptAnalysisProvider);
      expect(s.hasError, isTrue);
      expect(s.error!.kind, PtErrorKind.offline);
      expect(s.analysis, isNull);
      c.read(ptAnalysisProvider.notifier).retry();
      await _settle();
      s = c.read(ptAnalysisProvider);
      expect(s.status, PtAnalysisStatus.ready);
      expect(repo.calls, 2);
    });

    test('sau lỗi, đổi số đo gọi lại dù cùng thông số', () async {
      final (c, repo) = _make();
      repo.failures = 1;
      c.listen(ptAnalysisProvider, (_, _) {});
      await _settle();
      expect(c.read(ptAnalysisProvider).hasError, isTrue);
      c.read(ptMeasureProvider.notifier).setFacing(181);
      await _settle();
      expect(c.read(ptAnalysisProvider).status, PtAnalysisStatus.ready);
    });
  });

  test(
    'chỉnh đi rồi chỉnh lại trong lúc chờ thì bỏ yêu cầu đang chờ',
    () async {
      final (c, repo) = _make(debounce: const Duration(milliseconds: 20));
      c.listen(ptAnalysisProvider, (_, _) {});
      await _settle();
      expect(repo.calls, 1);

      c.read(ptMeasureProvider.notifier).setFacing(90);
      await _settle();
      c.read(ptMeasureProvider.notifier).setFacing(180);
      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(repo.calls, 1, reason: 'không gọi cho góc 90° đã bỏ');
      final state = c.read(ptAnalysisProvider);
      expect(state.status, PtAnalysisStatus.ready);
      expect(state.request!.facingDeg, 180);
    },
  );
}
