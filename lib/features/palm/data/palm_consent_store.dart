import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Lưu việc người dùng đã đồng ý xử lý ảnh bàn tay theo NĐ13, theo từng tài
/// khoản. Đổi nội dung cam kết thì tăng [version] để hỏi lại.
abstract interface class PalmConsentStore {
  Future<bool> isAccepted(String userId);
  Future<void> setAccepted(String userId, {required bool accepted});
}

class SecurePalmConsentStore implements PalmConsentStore {
  const SecurePalmConsentStore(this._storage);

  static const version = 1;
  final FlutterSecureStorage _storage;

  String _key(String userId) => 'palm_consent_v$version:$userId';

  @override
  Future<bool> isAccepted(String userId) async =>
      await _storage.read(key: _key(userId)) == '1';

  @override
  Future<void> setAccepted(String userId, {required bool accepted}) => accepted
      ? _storage.write(key: _key(userId), value: '1')
      : _storage.delete(key: _key(userId));
}

final palmConsentStoreProvider = Provider<PalmConsentStore>(
  (_) => const SecurePalmConsentStore(FlutterSecureStorage()),
);
