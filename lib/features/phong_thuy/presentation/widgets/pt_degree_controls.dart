import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_compass.dart';
import '../../domain/pt_format.dart';
import '../../state/pt_hub_state.dart';
import 'pt_chips.dart';
import 'pt_degree_field.dart';

/// Điều khiển số đo ngoài mặt la bàn, gọn như bản web trên điện thoại:
/// hàng "− thanh trượt + ô độ" rồi 8 chip hướng viết tắt trên một hàng.
/// Cùng một số đo với la bàn, sửa chỗ nào cũng khớp.
class PtDegreeControls extends StatelessWidget {
  const PtDegreeControls({
    required this.deg,
    required this.onChanged,
    required this.mode,
    super.key,
  });

  final double deg;
  final ValueChanged<double> onChanged;
  final PtViewMode mode;

  @override
  Widget build(BuildContext context) {
    final researcher = mode == PtViewMode.researcher;
    final nearest = ptNearestDirectionIndex(deg);
    final reading = PtCompassReading.at(deg);
    final scaled = MediaQuery.textScalerOf(context).scale(1) > 1.15;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _StepButton(
              icon: Icons.remove_rounded,
              label: 'Giảm một độ',
              onTap: () => onChanged(deg - 1),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: HeritageColors.crimson,
                  inactiveTrackColor: HeritageColors.gold.withValues(
                    alpha: 0.4,
                  ),
                  thumbColor: HeritageColors.crimson,
                  overlayColor: HeritageColors.crimson.withValues(alpha: 0.12),
                ),
                child: Semantics(
                  label: 'Thanh chỉnh độ la bàn',
                  child: Slider(
                    value: deg.clamp(0, 359.9),
                    max: 359.9,
                    onChanged: onChanged,
                  ),
                ),
              ),
            ),
            _StepButton(
              icon: Icons.add_rounded,
              label: 'Tăng một độ',
              onTap: () => onChanged(deg + 1),
            ),
            const SizedBox(width: 6),
            PtDegreeField(deg: deg, onChanged: onChanged),
          ],
        ),
        const SizedBox(height: 10),
        // Dễ chạm: chip viết tắt một hàng 8 ô; Chuyên sâu (nhãn dài) hoặc chữ
        // lớn thì xếp 4 × 2.
        PtChipRows(
          perRow: researcher || scaled ? 4 : 8,
          children: [
            for (var i = 0; i < ptEightDirections.length; i++)
              PtDirectionChip(
                label: ptDirectionShort[i],
                sub: researcher
                    ? '${_sonAt(ptEightDirections[i].$2)} ${ptEightDirections[i].$2}°'
                    : null,
                semantic:
                    '${ptEightDirections[i].$1} (${ptEightDirections[i].$2}°)',
                selected: i == nearest,
                onTap: () => onChanged(ptEightDirections[i].$2.toDouble()),
              ),
          ],
        ),
        if (researcher) ...[
          const SizedBox(height: 8),
          Text(
            'Sơn hiện tại: ${reading.facing.name} · ${reading.facing.yuanLong} Nguyên Long · ${reading.facing.element}',
            style: HeritageText.sans(size: 11, color: HeritageColors.inkMuted),
          ),
        ],
      ],
    );
  }

  static String _sonAt(int deg) =>
      PtCompassReading.at(deg.toDouble()).facing.name;
}

/// Nút vuông − / + cạnh thanh trượt.
class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: HeritageColors.silkIvory,
          border: Border.all(color: HeritageColors.gold),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 20, color: HeritageColors.crimson),
      ),
    ),
  );
}
