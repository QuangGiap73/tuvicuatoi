import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class OnboardingStore {
  Future<bool> hasSeen();
  Future<void> markSeen();
}

class SecureOnboardingStore implements OnboardingStore {
  const SecureOnboardingStore(this._storage);

  static const _key = 'has_seen_onboarding';
  final FlutterSecureStorage _storage;

  @override
  Future<bool> hasSeen() async => await _storage.read(key: _key) == 'true';

  @override
  Future<void> markSeen() => _storage.write(key: _key, value: 'true');
}

final onboardingStoreProvider = Provider<OnboardingStore>(
  (_) => const SecureOnboardingStore(FlutterSecureStorage()),
);
