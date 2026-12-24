import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/auth_user.dart';

/// Bản sao hồ sơ người dùng lần đăng nhập gần nhất, để mở app ngay (không chờ
/// mạng) và không bị đăng xuất oan khi máy chủ/mạng đang trục trặc. Nằm trong
/// kho lưu trữ an toàn cùng với token. Mọi lỗi đọc/ghi đều được nuốt: thiếu
/// bản sao chỉ làm app quay về cách khởi động cũ (gọi `me`).
abstract interface class UserCache {
  Future<AuthUser?> read();
  Future<void> write(AuthUser user);
  Future<void> clear();
}

class SecureUserCache implements UserCache {
  const SecureUserCache(this._storage);
  static const _key = 'auth_user_cache';
  final FlutterSecureStorage _storage;

  @override
  Future<AuthUser?> read() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null || raw.isEmpty) return null;
      final json = jsonDecode(raw);
      if (json is! Map) return null;
      final user = AuthUser.fromJson(Map<String, dynamic>.from(json));
      return user.id.isEmpty ? null : user;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(AuthUser user) async {
    try {
      await _storage.write(key: _key, value: jsonEncode(user.toJson()));
    } catch (_) {}
  }

  @override
  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } catch (_) {}
  }
}

final userCacheProvider = Provider<UserCache>(
  (_) => const SecureUserCache(FlutterSecureStorage()),
);
