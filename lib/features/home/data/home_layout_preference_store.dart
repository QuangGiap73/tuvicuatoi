import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum HomeLayoutVersion {
  classic,
  alternative;

  String get storageValue => name;

  static HomeLayoutVersion fromStorage(String? value) =>
      value == alternative.name ? alternative : classic;
}

abstract interface class HomeLayoutPreferenceStore {
  Future<HomeLayoutVersion> read();
  Future<void> write(HomeLayoutVersion version);
}

class SecureHomeLayoutPreferenceStore implements HomeLayoutPreferenceStore {
  const SecureHomeLayoutPreferenceStore(this._storage);

  static const _key = 'home_layout_version';
  final FlutterSecureStorage _storage;

  @override
  Future<HomeLayoutVersion> read() async =>
      HomeLayoutVersion.fromStorage(await _storage.read(key: _key));

  @override
  Future<void> write(HomeLayoutVersion version) =>
      _storage.write(key: _key, value: version.storageValue);
}

final homeLayoutPreferenceStoreProvider = Provider<HomeLayoutPreferenceStore>(
  (_) => const SecureHomeLayoutPreferenceStore(FlutterSecureStorage()),
);
