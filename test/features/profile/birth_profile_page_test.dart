import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/data/auth_repository.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/profile/data/profile_repository.dart';
import 'package:tuvicuatoi/features/profile/domain/birth_profile_form.dart';
import 'package:tuvicuatoi/features/profile/presentation/birth_profile_page.dart';
import 'package:dio/dio.dart';

import '../daily_fortune/daily_page_harness.dart';

class _FakeRepo extends ProfileRepository {
  _FakeRepo() : super(Dio());
  final sent = <BirthProfileForm>[];
  Object? failure;

  @override
  Future<AuthUser?> updateProfile(BirthProfileForm form) async {
    sent.add(form);
    if (failure != null) throw failure!;
    return AuthUser(
      id: 'u1',
      email: 'a@b.vn',
      fullName: form.fullName.trim(),
      coinBalance: 90,
      isPremium: false,
      role: 'member',
      authProvider: 'credentials',
      phone: form.phone,
      birthDate: form.date?.apiValue,
      birthTime: form.solarTime,
      gender: form.gender?.apiValue,
    );
  }
}

AuthSession _session({String? birthDate = '2004-08-23'}) => AuthSession(
  token: 't',
  user: AuthUser(
    id: 'u1',
    email: 'a@b.vn',
    fullName: 'Nguyễn Hoàng Tùng',
    coinBalance: 90,
    isPremium: false,
    role: 'member',
    authProvider: 'credentials',
    phone: '0912345678',
    birthDate: birthDate,
    birthTime: birthDate == null ? null : '14:10',
    gender: birthDate == null ? null : 'Nam',
  ),
);

late _FakeRepo _repo;
late ProviderContainer _container;

Future<void> _pump(WidgetTester tester, {AuthSession? session}) async {
  tester.view.physicalSize = const Size(362, 900) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _repo = _FakeRepo();
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(
        path: '/start',
        builder: (_, _) => Scaffold(
          body: Center(
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => context.push(AppRoute.personalProfile),
                child: const Text('MỞ'),
              ),
            ),
          ),
        ),
      ),
      GoRoute(
        path: AppRoute.personalProfile,
        builder: (_, _) => const BirthProfilePage(),
      ),
    ],
  );
  final List<Override> overrides = [
    authControllerProvider.overrideWith(() => FakeAuth(session ?? _session())),
    profileRepositoryProvider.overrideWithValue(_repo),
  ];
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  // Ở app thật phiên đăng nhập đã nạp xong trước khi người dùng vào trang.
  await ProviderScope.containerOf(
    tester.element(find.byType(Scaffold).first),
  ).read(authControllerProvider.future);
  await tester.tap(find.text('MỞ'));
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  _container = ProviderScope.containerOf(
    tester.element(find.byType(BirthProfilePage)),
  );
}

Future<void> _end(WidgetTester tester) => tester.pumpWidget(const SizedBox());

Future<void> _tapSave(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Lưu Thay Đổi'));
  await tester.tap(find.text('Lưu Thay Đổi'));
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('hiện dữ liệu hồ sơ và thẻ đồng bộ Nạp Âm, Mệnh Quái', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Hồ Sơ Bản Mệnh Chung'), findsOneWidget);
    expect(find.text('Nguyễn Hoàng Tùng'), findsOneWidget);
    expect(find.text('0912 345 678'), findsOneWidget);
    expect(find.text('23/08/2004'), findsOneWidget);
    expect(find.text('Mùi 13–15'), findsOneWidget);
    expect(find.text('Nam · Dương Nam'), findsOneWidget);
    expect(find.text('Nữ · Dương Nữ'), findsOneWidget);
    expect(
      find.textContaining('Nạp Âm (Tuyền Trung Thủy) và Mệnh Quái (Khôn Thổ)'),
      findsOneWidget,
    );
    await _end(tester);
  });

  testWidgets('chưa khai ngày sinh: thẻ đồng bộ và nút giới tính rút gọn', (
    tester,
  ) async {
    await _pump(tester, session: _session(birthDate: null));
    expect(find.text('Chọn ngày'), findsOneWidget);
    expect(find.text('Chọn giờ'), findsOneWidget);
    expect(find.text('Nam'), findsOneWidget);
    expect(find.text('Nữ'), findsOneWidget);
    expect(find.textContaining('Nạp Âm và Mệnh Quái'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('đổi giới tính cập nhật thẻ đồng bộ, lưu gửi đúng và quay lại', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Nữ · Dương Nữ'));
    await tester.pump();
    // 2004 nữ: 4 + 6 = 10 → 1: cung Khảm Thủy.
    expect(find.textContaining('Mệnh Quái (Khảm Thủy)'), findsOneWidget);

    await _tapSave(tester);

    expect(_repo.sent, hasLength(1));
    final sent = _repo.sent.single;
    expect(sent.gender?.apiValue, 'Nữ');
    expect(sent.phone, '0912345678');
    // Canh Mùi không đổi nên giữ giờ 14:10 đã lưu.
    expect(sent.solarTime, '14:10');
    // Hồ sơ trả về được áp vào phiên đăng nhập.
    expect(_container.read(authControllerProvider).value?.user.gender, 'Nữ');
    // Đã quay lại màn trước.
    expect(find.byType(BirthProfilePage), findsNothing);
    await _end(tester);
  });

  testWidgets('không sửa gì thì không gọi máy chủ', (tester) async {
    await _pump(tester);
    await _tapSave(tester);
    expect(_repo.sent, isEmpty);
    expect(find.byType(BirthProfilePage), findsNothing);
    await _end(tester);
  });

  testWidgets('họ tên trống bị chặn, số điện thoại sai báo lỗi', (
    tester,
  ) async {
    await _pump(tester);
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), '');
    await tester.enterText(fields.at(1), '123');
    await _tapSave(tester);
    expect(find.text('Vui lòng nhập họ và tên.'), findsOneWidget);
    expect(find.text('Số điện thoại cần 9–11 chữ số.'), findsOneWidget);
    expect(_repo.sent, isEmpty);
    await _end(tester);
  });

  testWidgets('máy chủ từ chối: ở lại trang và hiện lỗi', (tester) async {
    await _pump(tester);
    _repo.failure = const AuthException('Dữ liệu không hợp lệ');
    await tester.enterText(find.byType(EditableText).at(0), 'Tên Mới');
    await _tapSave(tester);
    expect(find.text('Dữ liệu không hợp lệ'), findsOneWidget);
    expect(find.byType(BirthProfilePage), findsOneWidget);
    expect(find.text('Lưu Thay Đổi'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('chọn canh giờ từ bảng BS-03', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Mùi 13–15'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('Dậu 17–19'));
    await tester.pump();
    await tester.tap(find.text('Xác Nhận Giờ Sinh'));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Dậu 17–19'), findsOneWidget);
    await _end(tester);
  });
}
