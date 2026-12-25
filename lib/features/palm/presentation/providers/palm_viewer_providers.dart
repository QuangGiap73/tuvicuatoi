import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../horoscope/presentation/controllers/my_charts_controller.dart';
import '../../domain/palm_viewer.dart';

/// Lá số người dùng chọn thay cho hồ sơ của mình (`null` = hồ sơ của tôi).
/// Đổi tài khoản thì quay về hồ sơ của tôi.
class PalmViewerChoice extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(authSessionUserIdProvider);
    return null;
  }

  void select(String? chartId) => state = chartId;
}

final palmViewerChoiceProvider = NotifierProvider<PalmViewerChoice, String?>(
  PalmViewerChoice.new,
);

/// Hồ sơ của chính người dùng: chỉ dựng lại khi tên, giới tính hoặc ngày sinh
/// đổi (không dựng lại khi số Xu hay ảnh đại diện đổi).
final palmOwnViewerProvider = Provider<PalmViewer?>(
  (ref) => ref.watch(
    authControllerProvider.select((auth) {
      final user = auth.asData?.value?.user;
      return user == null ? null : PalmViewer.fromAuthUser(user);
    }),
  ),
);

/// Người được xem chỉ tay: lá số đang chọn, hoặc hồ sơ của tôi.
final palmViewerProvider = Provider<PalmViewer?>((ref) {
  final choice = ref.watch(palmViewerChoiceProvider);
  if (choice != null) {
    final charts = ref.watch(
      myChartsControllerProvider.select((s) => s.charts),
    );
    for (final chart in charts) {
      if (chart.id == choice) return PalmViewer.fromChart(chart);
    }
  }
  return ref.watch(palmOwnViewerProvider);
});
