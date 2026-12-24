import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../onboarding/presentation/controllers/onboarding_seen_controller.dart';

/// Các bước khởi động thật của app: đọc cờ onboarding và khôi phục phiên đăng
/// nhập (đọc token, gọi `me`). Splash chỉ hiển thị tiến độ theo hai bước này.
@immutable
class StartupSteps {
  const StartupSteps({
    required this.onboardingReady,
    required this.sessionReady,
  });

  final bool onboardingReady;
  final bool sessionReady;

  bool get isDone => onboardingReady && sessionReady;

  /// Mức tiến độ tối thiểu (0–1) theo số bước đã xong.
  double get floor => .1 + (onboardingReady ? .3 : 0) + (sessionReady ? .6 : 0);

  @override
  bool operator ==(Object other) =>
      other is StartupSteps &&
      other.onboardingReady == onboardingReady &&
      other.sessionReady == sessionReady;

  @override
  int get hashCode => Object.hash(onboardingReady, sessionReady);
}

/// Chỉ rebuild khi một bước đổi trạng thái xong/chưa xong, không rebuild theo
/// nội dung của phiên hay cờ onboarding.
final startupStepsProvider = Provider<StartupSteps>((ref) {
  final onboarding = ref.watch(
    onboardingSeenProvider.select((state) => !state.isLoading),
  );
  final session = ref.watch(
    authControllerProvider.select((state) => !state.isLoading),
  );
  return StartupSteps(onboardingReady: onboarding, sessionReady: session);
});
