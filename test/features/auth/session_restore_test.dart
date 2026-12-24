import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/storage/token_storage.dart';
import 'package:tuvicuatoi/features/auth/data/auth_repository.dart';
import 'package:tuvicuatoi/features/auth/data/user_cache.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';

class _Token implements TokenStorage {
  _Token(this.token);
  String? token;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String value) async => token = value;
  @override
  Future<void> clear() async => token = null;
}

class _Cache implements UserCache {
  _Cache([this.user]);
  AuthUser? user;
  @override
  Future<AuthUser?> read() async => user;
  @override
  Future<void> write(AuthUser value) async => user = value;
  @override
  Future<void> clear() async => user = null;
}

AuthUser _user({String name = 'Tùng', int coins = 100}) => AuthUser(
  id: '1',
  email: 'tung@example.com',
  fullName: name,
  coinBalance: coins,
  isPremium: false,
  role: 'user',
  authProvider: 'email',
);

/// `me()` trả hồ sơ, hoặc ném lỗi tuỳ kịch bản.
class _Repo extends AuthRepository {
  _Repo({this.user, this.error}) : super(Dio());
  AuthUser? user;
  Object? error;
  int calls = 0;

  @override
  Future<AuthUser> me() async {
    calls++;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (error != null) throw error!;
    return user!;
  }
}

ProviderContainer _container(_Token token, _Cache cache, _Repo repo) {
  final container = ProviderContainer(
    overrides: [
      tokenStorageProvider.overrideWithValue(token),
      userCacheProvider.overrideWithValue(cache),
      authRepositoryProvider.overrideWithValue(repo),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 200));

void main() {
  test('AuthUser.toJson rồi fromJson cho lại đúng hồ sơ', () {
    const user = AuthUser(
      id: '9',
      email: 'a@b.c',
      fullName: 'Nguyễn A',
      coinBalance: 12,
      isPremium: true,
      role: 'member',
      authProvider: 'google',
      avatarUrl: 'https://x/y.png',
      packageName: 'Gói Vàng',
      unlimitedCoins: true,
      savedChartsCount: 3,
    );
    final back = AuthUser.fromJson(user.toJson());
    expect(back.toJson(), user.toJson());
  });

  test(
    'máy chủ sập khi có bản sao hồ sơ: vẫn đăng nhập, không xoá token',
    () async {
      final token = _Token('tk');
      final cache = _Cache(_user());
      final repo = _Repo(error: const AuthException('Không kết nối được'));
      final container = _container(token, cache, repo);

      final session = await container.read(authControllerProvider.future);
      expect(session?.user.fullName, 'Tùng');
      await _settle();
      expect(container.read(authControllerProvider).value, isNotNull);
      expect(token.token, 'tk');
      expect(cache.user, isNotNull);
    },
  );

  test('có bản sao hồ sơ: mở ngay rồi cập nhật hồ sơ mới ở nền', () async {
    final token = _Token('tk');
    final cache = _Cache(_user(coins: 100));
    final repo = _Repo(user: _user(coins: 250));
    final container = _container(token, cache, repo);

    final session = await container.read(authControllerProvider.future);
    expect(session?.user.coinBalance, 100); // không chờ mạng
    await _settle();
    expect(container.read(authControllerProvider).value?.user.coinBalance, 250);
    expect(cache.user?.coinBalance, 250); // bản sao được làm mới
  });

  test('token hết hạn (401): xoá token và đăng xuất', () async {
    final token = _Token('tk');
    final cache = _Cache(_user());
    final repo = _Repo(
      error: const AuthException('Hết hạn', unauthorized: true),
    );
    final container = _container(token, cache, repo);

    await container.read(authControllerProvider.future);
    await _settle();
    expect(container.read(authControllerProvider).value, isNull);
    expect(token.token, isNull);
    expect(cache.user, isNull);
  });

  test('chưa có bản sao + máy chủ sập: giữ token để lần sau thử lại', () async {
    final token = _Token('tk');
    final cache = _Cache();
    final repo = _Repo(error: const AuthException('Không kết nối được'));
    final container = _container(token, cache, repo);

    final session = await container.read(authControllerProvider.future);
    expect(session, isNull);
    expect(token.token, 'tk');
  });

  test('chưa có bản sao + token bị từ chối: xoá token', () async {
    final token = _Token('tk');
    final repo = _Repo(error: const AuthException('x', unauthorized: true));
    final container = _container(token, _Cache(), repo);

    await container.read(authControllerProvider.future);
    expect(token.token, isNull);
  });

  test('chưa có bản sao + me() thành công: ghi bản sao cho lần sau', () async {
    final token = _Token('tk');
    final cache = _Cache();
    final repo = _Repo(user: _user());
    final container = _container(token, cache, repo);

    await container.read(authControllerProvider.future);
    await _settle();
    expect(cache.user?.id, '1');
  });

  test('đăng xuất xoá bản sao hồ sơ', () async {
    final token = _Token('tk');
    final cache = _Cache(_user());
    final repo = _Repo(user: _user());
    final container = _container(token, cache, repo);

    await container.read(authControllerProvider.future);
    await _settle();
    await container.read(authControllerProvider.notifier).logout();
    await _settle();
    expect(cache.user, isNull);
    expect(token.token, isNull);
  });
}
