import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Kho khoá–giá trị chuỗi cho cài đặt. Tách thành interface để test dùng bản
/// trong bộ nhớ và để đổi sang kho khác mà không đụng tới controller.
abstract interface class AppSettingsStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class SecureAppSettingsStore implements AppSettingsStore {
  const SecureAppSettingsStore(this._storage);
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);
}

final appSettingsStoreProvider = Provider<AppSettingsStore>(
  (_) => const SecureAppSettingsStore(FlutterSecureStorage()),
);
