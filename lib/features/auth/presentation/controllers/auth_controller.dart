import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/token_storage.dart';
import '../../data/auth_repository.dart';
import '../../data/google_auth_service.dart';
import '../../data/apple_auth_service.dart';
import '../../domain/auth_user.dart';

class AuthController extends AsyncNotifier<AuthSession?> {
  @override
  Future<AuthSession?> build() async {
    final storage = ref.read(tokenStorageProvider);
    final token = await storage.read();
    if (token == null || token.isEmpty) return null;

    try {
      final user = await ref.read(authRepositoryProvider).me();
      return AuthSession(token: token, user: user);
    } catch (_) {
      await storage.clear();
      return null;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final session = await ref
          .read(authRepositoryProvider)
          .login(email: email, password: password);
      await ref.read(tokenStorageProvider).write(session.token);
      return session;
    });
    return !state.hasError;
  }

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String? referralCode,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final session = await ref
          .read(authRepositoryProvider)
          .register(
            email: email,
            password: password,
            fullName: fullName,
            phone: phone,
            referralCode: referralCode,
          );
      await ref.read(tokenStorageProvider).write(session.token);
      return session;
    });
    return !state.hasError;
  }

  Future<bool> loginWithGoogle() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final credential = await ref.read(googleAuthServiceProvider).getIdToken();
      final session = await ref
          .read(authRepositoryProvider)
          .loginWithGoogle(credential);
      await ref.read(tokenStorageProvider).write(session.token);
      return session;
    });
    return !state.hasError;
  }

  Future<bool> loginWithApple() async {
    final previous = state.asData?.value;
    state = const AsyncLoading();
    try {
      final credential = await ref
          .read(appleAuthServiceProvider)
          .authenticate();
      if (credential == null) {
        state = AsyncData(previous);
        return false;
      }
      final session = await ref
          .read(authRepositoryProvider)
          .loginWithApple(
            identityToken: credential.identityToken!,
            authorizationCode: credential.authorizationCode,
            givenName: credential.givenName,
            familyName: credential.familyName,
          );
      await ref.read(tokenStorageProvider).write(session.token);
      state = AsyncData(session);
      return true;
    } catch (error, stack) {
      state = AsyncError(error, stack);
      return false;
    }
  }

  Future<void> refreshProfile() async {
    final session = state.asData?.value;
    if (session == null) return;
    final user = await ref.read(authRepositoryProvider).me();
    state = AsyncData(AuthSession(token: session.token, user: user));
  }

  void applyAvatarUrl(String avatarUrl) {
    final session = state.asData?.value;
    if (session == null || avatarUrl.trim().isEmpty) return;
    state = AsyncData(
      AuthSession(
        token: session.token,
        user: session.user.withAvatarUrl(avatarUrl.trim()),
      ),
    );
  }

  void applyProfileDetails({
    required String fullName,
    required String phone,
    required String birthDate,
    required String birthTime,
    required String gender,
  }) {
    final session = state.asData?.value;
    if (session == null) return;
    state = AsyncData(
      AuthSession(
        token: session.token,
        user: session.user.withProfileDetails(
          fullName: fullName.trim(),
          phone: phone.trim(),
          birthDate: birthDate.trim(),
          birthTime: birthTime.trim(),
          gender: gender.trim(),
        ),
      ),
    );
  }

  void applyCoinBalance(int coinBalance) {
    final session = state.asData?.value;
    if (session == null) return;
    state = AsyncData(
      AuthSession(
        token: session.token,
        user: session.user.withAiUsage(coinBalance: coinBalance),
      ),
    );
  }

  void applyMembership({required String packageCode, DateTime? expiryDate}) {
    final session = state.asData?.value;
    if (session == null || packageCode.trim().isEmpty) return;
    state = AsyncData(
      AuthSession(
        token: session.token,
        user: session.user.withMembership(
          packageCode: packageCode,
          expiryDate: expiryDate,
        ),
      ),
    );
  }

  void applyAiUsage({
    int? coinBalance,
    int? dailyAiQuestionsLeft,
    int? dailyQuestionsUsed,
    int? aiDailyLimit,
    bool? hasUnlimitedAi,
  }) {
    final session = state.asData?.value;
    if (session == null) return;
    state = AsyncData(
      AuthSession(
        token: session.token,
        user: session.user.withAiUsage(
          coinBalance: coinBalance,
          dailyAiQuestionsLeft: dailyAiQuestionsLeft,
          dailyQuestionsUsed: dailyQuestionsUsed,
          aiDailyLimit: aiDailyLimit,
          hasUnlimitedAi: hasUnlimitedAi,
        ),
      ),
    );
  }

  void applyChartSave({
    int? coinBalance,
    int? savedChartsCount,
    int? maxSavedCharts,
  }) {
    final session = state.asData?.value;
    if (session == null) return;
    state = AsyncData(
      AuthSession(
        token: session.token,
        user: session.user.withChartSave(
          coinBalance: coinBalance,
          savedChartsCount: savedChartsCount,
          maxSavedCharts: maxSavedCharts,
        ),
      ),
    );
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    try {
      await ref.read(authRepositoryProvider).logout();
      await ref.read(googleAuthServiceProvider).signOut();
    } catch (_) {
      // Đăng xuất cục bộ vẫn phải hoàn tất nếu máy chủ không khả dụng.
    } finally {
      await ref.read(tokenStorageProvider).clear();
      state = const AsyncData(null);
    }
  }

  Future<void> deleteAccount() async {
    if (state.asData?.value == null) {
      throw const AuthException('Phiên đăng nhập không hợp lệ.');
    }

    await ref.read(authRepositoryProvider).deleteAccount();
    try {
      await ref.read(googleAuthServiceProvider).signOut();
    } catch (_) {
      // Tài khoản trên server đã bị xóa; lỗi đăng xuất Google cục bộ không
      // được phép giữ lại phiên đăng nhập của ứng dụng.
    }
    await ref.read(tokenStorageProvider).clear();
    state = const AsyncData(null);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthSession?>(AuthController.new);

/// Identity key for state that must never be shared between user sessions.
///
/// It intentionally becomes `null` while signing out or switching accounts so
/// dependent providers clear the previous user's cached data immediately.
final authSessionUserIdProvider = Provider<String?>((ref) {
  return ref.watch(
    authControllerProvider.select((state) => state.asData?.value?.user.id),
  );
});
