import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../data/onboarding_store.dart';

/// Có ép hiện onboarding mỗi lần mở app không (xem `AppConfig`). Tách thành
/// provider để test ghi đè được, vì test cũng chạy ở chế độ debug.
final alwaysShowOnboardingProvider = Provider<bool>(
  (_) => AppConfig.alwaysShowOnboarding,
);

/// Người dùng đã xem onboarding chưa. Router dùng giá trị này để quyết định
/// mở app ở onboarding hay ở màn chào.
class OnboardingSeenController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    // Build debug ép luôn hiện onboarding để kiểm tra giao diện.
    if (ref.read(alwaysShowOnboardingProvider)) return false;
    try {
      return await ref.read(onboardingStoreProvider).hasSeen();
    } catch (_) {
      // Không đọc được kho an toàn: coi như đã xem, đừng chặn người dùng.
      return true;
    }
  }

  Future<void> markSeen() async {
    state = const AsyncData(true);
    try {
      await ref.read(onboardingStoreProvider).markSeen();
    } catch (_) {
      // Ghi thất bại chỉ khiến lần sau hiện lại onboarding; không phải lỗi.
    }
  }
}

final onboardingSeenProvider =
    AsyncNotifierProvider<OnboardingSeenController, bool>(
      OnboardingSeenController.new,
    );
