import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/birth/birth_profile.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/quick_chart.dart';
import '../controllers/my_charts_controller.dart';

/// Danh sách dòng của BS-07. Chỉ theo dõi kho lá số và hai trường ngày/giờ
/// sinh của hồ sơ (không dựng lại khi số Xu hay ảnh đại diện đổi).
final quickChartEntriesProvider = Provider.autoDispose<List<QuickChartEntry>>((
  ref,
) {
  final charts = ref.watch(myChartsControllerProvider.select((s) => s.charts));
  final (birthDate, birthTime) = ref.watch(
    authControllerProvider.select((auth) {
      final user = auth.asData?.value?.user;
      return (user?.birthDate, user?.birthTime);
    }),
  );
  return buildQuickChartEntries(
    charts,
    profileDate: BirthDate.tryParse(birthDate),
    profileHour: BirthHour.tryParse(birthTime),
  );
});
