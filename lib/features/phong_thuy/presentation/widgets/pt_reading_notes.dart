import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_compass.dart';
import '../../domain/pt_format.dart';
import '../../state/pt_hub_state.dart';

/// Chú giải màu của la bàn và cảnh báo khi số đo sát ranh / lệch sang Sơn bên.
class PtReadingNotes extends StatelessWidget {
  const PtReadingNotes({required this.reading, required this.mode, super.key});

  final PtCompassReading reading;
  final PtViewMode mode;

  /// Lời cảnh báo (tiêu đề, nội dung) theo web; null khi số đo nằm giữa Sơn.
  static (String, String)? warning(PtCompassReading r, PtViewMode mode) {
    final researcher = mode == PtViewMode.researcher;
    final deg = ptFormatDeg(r.normalizedDeg);
    final offset = ptFormatDeg(r.offsetFromCenterDeg.abs());
    if (r.khongVong != null) {
      return researcher
          ? (
              'Cảnh báo ${r.khongVong}',
              'Góc đo $deg° nằm sát ranh giới phân vùng (${r.khongVong}): nên đo lại bằng la bàn phẳng tại sảnh cửa chính để chốt hướng chính xác.',
            )
          : (
              'Góc đo nằm sát ranh giới giữa hai hướng',
              'Hệ thống đã tự cân chỉnh theo góc $deg°. Bạn có thể đo lại chậm rãi ngay tại cửa chính để chốt số độ chuẩn nhất.',
            );
    }
    final kiem = r.kiemMountain;
    if (r.lineStatus == PtLineStatus.kiemHuong && kiem != null) {
      return researcher
          ? (
              'Kiêm hướng ${r.facing.name} kiêm ${kiem.name} ($offset°)',
              'Hướng nhà lệch nhẹ $offset° về phía ${kiem.name}: có thể so sánh Hạ Quái và Thế Quái khi lập tinh bàn.',
            )
          : (
              'Hướng nhà hơi lệch nhẹ sang góc bên cạnh',
              'Hệ thống đã tự cân chỉnh theo góc $deg°. Bạn có thể đo lại chậm rãi ngay tại cửa chính để chốt số độ chuẩn nhất.',
            );
    }
    if (r.lineStatus == PtLineStatus.warningKiem &&
        researcher &&
        kiem != null) {
      return (
        'Cận kiêm hướng ($offset°)',
        'Số đo đang lệch dần về phía ${kiem.name}.',
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final researcher = mode == PtViewMode.researcher;
    final warn = warning(reading, mode);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 14,
          runSpacing: 6,
          children: [
            _Legend(
              color: const Color(0xFF7D1E16),
              text: researcher
                  ? 'Hướng nhà (${reading.facing.name})'
                  : 'Mặt tiền (${reading.facing.direction})',
            ),
            _Legend(
              color: const Color(0xFF2F5D45),
              text: researcher
                  ? 'Tọa hậu (${reading.sitting.name})'
                  : 'Lưng nhà (${reading.sitting.direction})',
            ),
            _Legend(
              color: HeritageColors.gold,
              text: researcher ? 'Thước đồng 360°' : 'Vòng độ 360°',
              ring: true,
            ),
          ],
        ),
        if (warn != null) ...[
          const SizedBox(height: 10),
          Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1D6),
                border: Border.all(color: HeritageColors.bronze),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    warn.$1,
                    style: HeritageText.sans(
                      size: 13,
                      weight: 700,
                      color: HeritageColors.crimson,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    warn.$2,
                    style: HeritageText.sans(
                      size: 12,
                      color: HeritageColors.inkLabel,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text, this.ring = false});

  final Color color;
  final String text;
  final bool ring;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ring ? Colors.transparent : color,
          border: ring ? Border.all(color: color, width: 2) : null,
        ),
      ),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          text,
          style: HeritageText.sans(size: 11, color: HeritageColors.inkLabel),
        ),
      ),
    ],
  );
}
