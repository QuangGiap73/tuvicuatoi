import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../providers/pt_hub_provider.dart';
import '../providers/pt_sensor_provider.dart';
import '../../state/pt_hub_state.dart';
import 'pt_compass_dial.dart';
import 'pt_analysis_status.dart';
import 'pt_degree_controls.dart';
import 'pt_house_form.dart';
import 'pt_reading_notes.dart';
import 'pt_sensor_card.dart';

/// Phần 1 — La Kinh · Hướng nhà: la bàn kéo tay, thanh độ, chip 8 hướng, cảnh
/// báo sát ranh, hồ sơ nhà (năm xây / năm xem / ngày sinh / giới tính) và
/// trạng thái lập tinh bàn.
class PtPartLakinh extends ConsumerWidget {
  const PtPartLakinh({required this.onNext, super.key});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deg = ref.watch(ptMeasureProvider.select((s) => s.facingDeg));
    final settings = ref.watch(ptViewSettingsProvider);
    final measure = ref.read(ptMeasureProvider.notifier);
    final reading = ref.watch(ptMeasureProvider.select((s) => s.reading));
    final north = settings.orientation == PtOrientation.northTop;
    final tracking = ref.watch(ptSensorProvider.select((s) => s.isLive));
    // Chỉnh tay (kéo, thanh trượt, chip, ô độ) thì thôi theo cảm biến.
    void manual(double d) {
      ref.read(ptSensorProvider.notifier).stop();
      measure.setFacing(d);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          tracking
              ? 'Đang xoay theo điện thoại · hướng đo luôn ở đỉnh 12h'
              : north
              ? 'Đỉnh 12h = Bắc (0°) · Chạm hoặc kéo xoay trực tiếp trên mặt la bàn'
              : 'Đỉnh 12h = Nam (180°) · Chuẩn Cổ Học Lạc Thư — kéo xoay mặt La Kinh',
          textAlign: TextAlign.center,
          style: HeritageText.sans(size: 11, color: HeritageColors.inkMuted),
        ),
        const SizedBox(height: 8),
        PtCompassDial(
          facingDeg: deg,
          onChanged: manual,
          orientation: settings.orientation,
          mode: settings.mode,
          tracking: tracking,
        ),
        const SizedBox(height: 10),
        PtSensorCard(provider: ptSensorProvider),
        const SizedBox(height: 10),
        PtReadingNotes(reading: reading, mode: settings.mode),
        const SizedBox(height: 14),
        PtDegreeControls(deg: deg, onChanged: manual, mode: settings.mode),
        const SizedBox(height: 20),
        PtHouseForm(mode: settings.mode, onSaved: onNext),
        const SizedBox(height: 14),
        PtAnalysisStatusLine(mode: settings.mode),
        const SizedBox(height: 18),
        HeritageCapsButton(
          label: 'Xem Bản Đồ 9 Góc Nhà →',
          expand: true,
          shrinkLabel: true,
          onPressed: onNext,
        ),
      ],
    );
  }
}
