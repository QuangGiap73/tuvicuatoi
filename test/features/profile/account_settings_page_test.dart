import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/ai_chat/data/ai_chat_history_store.dart';
import 'package:tuvicuatoi/features/auth/data/auth_repository.dart'
    show AuthException;
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/profile/data/profile_repository.dart';
import 'package:tuvicuatoi/features/profile/presentation/account_settings_page.dart';
import 'package:tuvicuatoi/features/profile/presentation/providers/profile_providers.dart';

import '../ai_chat/chat_page_harness.dart' show MemoryHistoryStore;
import '../daily_fortune/daily_page_harness.dart' show FakeAuth;

class _FakeProfileRepository extends ProfileRepository {
  _FakeProfileRepository() : super(Dio());

  final calls = <({String current, String next})>[];
  Object? failure;

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    calls.add((current: currentPassword, next: newPassword));
    if (failure != null) throw failure!;
  }
}

class _DeletingAuth extends FakeAuth {
  _DeletingAuth() : super(const AuthSession(token: 't', user: _passwordUser));
  int deletes = 0;

  @override
  Future<void> deleteAccount() async => deletes++;
}

const _passwordUser = AuthUser(
  id: 'user-id',
  email: 'member@example.com',
  fullName: 'Thành viên',
  coinBalance: 100,
  isPremium: false,
  role: 'member',
  authProvider: 'credentials',
  hasPassword: true,
);

const _googleUser = AuthUser(
  id: 'g-id',
  email: 'g@example.com',
  fullName: 'Thành viên Google',
  coinBalance: 100,
  isPremium: false,
  role: 'member',
  authProvider: 'google',
);

late _FakeProfileRepository _repo;
late _DeletingAuth _auth;

Future<void> _pump(WidgetTester tester, {AuthUser user = _passwordUser}) async {
  tester.view.physicalSize = const Size(390 * 2, 1400 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _repo = _FakeProfileRepository();
  _auth = _DeletingAuth();
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const AccountSettingsPage()),
      GoRoute(
        path: AppRoute.forgotPassword,
        builder: (_, state) =>
            Scaffold(body: Text('quên:${state.uri.queryParameters['email']}')),
      ),
      GoRoute(
        path: AppRoute.login,
        builder: (_, _) => const Scaffold(body: Text('màn đăng nhập')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentProfileProvider.overrideWithValue(user),
        profileRepositoryProvider.overrideWithValue(_repo),
        authControllerProvider.overrideWith(() => _auth),
        aiChatHistoryStoreProvider.overrideWithValue(MemoryHistoryStore()),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  // Trang không đọc auth; nạp sẵn để phiên đăng nhập có mặt khi xóa tài khoản.
  await ProviderScope.containerOf(
    tester.element(find.byType(Scaffold).first),
  ).read(authControllerProvider.future);
  await tester.pump(const Duration(milliseconds: 100));
}

Finder get _fields => find.byType(TextField);

Future<void> _fill(
  WidgetTester tester,
  String current,
  String next,
  String confirm,
) async {
  await tester.enterText(_fields.at(0), current);
  await tester.enterText(_fields.at(1), next);
  await tester.enterText(_fields.at(2), confirm);
  await tester.pump();
}

Future<void> _submit(WidgetTester tester) async {
  await tester.ensureVisible(find.text('CẬP NHẬT MẬT KHẨU'));
  await tester.tap(find.text('CẬP NHẬT MẬT KHẨU'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('tài khoản mật khẩu: thẻ khóa sắp có, form 3 ô, vùng xóa', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Đổi Mật Khẩu & Bảo Mật'), findsOneWidget);
    expect(find.text('Khóa Nhật Ký Bằng FaceID'), findsOneWidget);
    expect(find.textContaining('Sắp có'), findsOneWidget);
    expect(find.text('ĐỔI MẬT KHẨU TÀI KHOẢN'), findsOneWidget);
    expect(find.text('Mật khẩu hiện tại'), findsOneWidget);
    expect(find.text('Xác nhận mật khẩu mới'), findsOneWidget);
    expect(find.text('XÓA TÀI KHOẢN VĨNH VIỄN'), findsOneWidget);

    await tester.tap(
      find.text('Khóa Nhật Ký Bằng FaceID'),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(
      find.text('Khóa Nhật Ký Bằng FaceID sẽ ra mắt trong bản cập nhật tới.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tài khoản Google: không có form, nói rõ cách đăng nhập', (
    tester,
  ) async {
    await _pump(tester, user: _googleUser);

    expect(find.text('Đang đăng nhập bằng Google'), findsOneWidget);
    expect(find.text('ĐỔI MẬT KHẨU TÀI KHOẢN'), findsNothing);
    expect(_fields, findsNothing);
    expect(find.text('XÓA TÀI KHOẢN VĨNH VIỄN'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('bỏ trống: báo lỗi từng ô và không gọi máy chủ', (tester) async {
    await _pump(tester);
    await _submit(tester);

    expect(find.text('Vui lòng nhập mật khẩu hiện tại'), findsOneWidget);
    expect(find.text('Mật khẩu cần ít nhất 8 ký tự'), findsOneWidget);
    expect(find.text('Vui lòng nhập lại mật khẩu mới'), findsOneWidget);
    expect(_repo.calls, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('mật khẩu mới trùng cũ hoặc xác nhận lệch đều bị chặn', (
    tester,
  ) async {
    await _pump(tester);
    await _fill(tester, 'MatKhauCu@123', 'MatKhauCu@123', 'khac');
    await _submit(tester);

    expect(
      find.text('Mật khẩu mới cần khác mật khẩu hiện tại'),
      findsOneWidget,
    );
    expect(find.text('Mật khẩu xác nhận chưa khớp'), findsOneWidget);
    expect(_repo.calls, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('sau lần bấm đầu, sửa lại thì lỗi tự mất', (tester) async {
    await _pump(tester);
    await _submit(tester);
    expect(find.text('Mật khẩu cần ít nhất 8 ký tự'), findsOneWidget);

    await tester.enterText(_fields.at(1), 'MatKhauMoi@2026');
    await tester.pump();
    expect(find.text('Mật khẩu cần ít nhất 8 ký tự'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('gõ mật khẩu mới thì hiện thanh độ mạnh', (tester) async {
    await _pump(tester);
    expect(find.textContaining('/4'), findsNothing);

    await tester.enterText(_fields.at(1), 'MatKhauMoi@2026');
    await tester.pump();
    expect(find.textContaining('Rất mạnh'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('đổi thành công: gửi đúng dữ liệu, xóa ô nhập, báo thành công', (
    tester,
  ) async {
    await _pump(tester);
    await _fill(tester, 'MatKhauCu@123', 'MatKhauMoi@2026', 'MatKhauMoi@2026');
    await _submit(tester);

    expect(_repo.calls, [(current: 'MatKhauCu@123', next: 'MatKhauMoi@2026')]);
    expect(find.text('Đổi mật khẩu thành công.'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      expect(tester.widget<TextField>(_fields.at(i)).controller!.text, isEmpty);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('mật khẩu hiện tại sai: báo dưới ô đó, sửa lại thì mất', (
    tester,
  ) async {
    await _pump(tester);
    _repo.failure = const PasswordChangeException(
      'Mật khẩu hiện tại không chính xác',
      field: 'currentPassword',
    );
    await _fill(tester, 'SaiRoi', 'MatKhauMoi@2026', 'MatKhauMoi@2026');
    await _submit(tester);

    expect(find.text('Mật khẩu hiện tại không chính xác'), findsOneWidget);
    expect(_fields.at(1), findsOneWidget);
    // Ô mới giữ nguyên để người dùng chỉ cần sửa ô sai.
    expect(
      tester.widget<TextField>(_fields.at(1)).controller!.text,
      'MatKhauMoi@2026',
    );

    await tester.enterText(_fields.at(0), 'DungRoi');
    await tester.pump();
    expect(find.text('Mật khẩu hiện tại không chính xác'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('lỗi chung từ máy chủ hiện thành dải đỏ phía trên nút', (
    tester,
  ) async {
    await _pump(tester);
    _repo.failure = const AuthException('Không có kết nối mạng.');
    await _fill(tester, 'MatKhauCu@123', 'MatKhauMoi@2026', 'MatKhauMoi@2026');
    await _submit(tester);

    expect(find.text('Không có kết nối mạng.'), findsOneWidget);
    expect(
      tester.widget<TextField>(_fields.at(0)).controller!.text,
      'MatKhauCu@123',
      reason: 'giữ nguyên chữ đã nhập để thử lại',
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('"Quên mật khẩu?" mở màn khôi phục kèm email', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Quên mật khẩu?'));
    await tester.pumpAndSettle();

    expect(find.text('quên:member@example.com'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('xóa tài khoản: phải xác nhận, "Giữ lại" thì không xóa', (
    tester,
  ) async {
    await _pump(tester);
    await tester.ensureVisible(find.text('XÓA TÀI KHOẢN VĨNH VIỄN'));
    await tester.tap(find.text('XÓA TÀI KHOẢN VĨNH VIỄN'));
    await tester.pumpAndSettle();

    expect(find.text('Xóa tài khoản vĩnh viễn?'), findsOneWidget);
    expect(find.textContaining('không thể hoàn tác'), findsOneWidget);
    expect(_auth.deletes, 0);

    await tester.tap(find.text('GIỮ LẠI TÀI KHOẢN'));
    await tester.pumpAndSettle();
    expect(find.text('Xóa tài khoản vĩnh viễn?'), findsNothing);
    expect(_auth.deletes, 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('xác nhận "Xóa vĩnh viễn": xóa rồi về màn đăng nhập', (
    tester,
  ) async {
    await _pump(tester);
    await tester.ensureVisible(find.text('XÓA TÀI KHOẢN VĨNH VIỄN'));
    await tester.tap(find.text('XÓA TÀI KHOẢN VĨNH VIỄN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('XÓA VĨNH VIỄN'));
    await tester.pumpAndSettle();

    expect(_auth.deletes, 1);
    expect(find.text('màn đăng nhập'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
