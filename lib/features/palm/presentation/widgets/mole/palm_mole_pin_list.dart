import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/palm_mole.dart';
import 'palm_mole_dot.dart';

/// Danh sách các nốt đã chấm: số thứ tự, đặc điểm, nút sửa và xoá.
class PalmMolePinList extends StatelessWidget {
  const PalmMolePinList({
    required this.pins,
    required this.selectedId,
    required this.onEdit,
    required this.onRemove,
    super.key,
  });

  final List<PalmMolePin> pins;
  final String? selectedId;
  final ValueChanged<String> onEdit;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.cardDarkTile,
    shadow: false,
    fillWidth: true,
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
    child: pins.isEmpty
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'Chưa có nốt ruồi nào. Chạm vào ảnh, đúng chỗ có nốt ruồi trên '
              'lòng bàn tay, để đặt một nốt.',
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 12,
                height: 1.5,
                color: HeritageColors.ritualText,
              ),
            ),
          )
        : Column(
            children: [
              for (var i = 0; i < pins.length; i++)
                _Row(
                  number: i + 1,
                  pin: pins[i],
                  selected: pins[i].id == selectedId,
                  onEdit: () => onEdit(pins[i].id),
                  onRemove: () => onRemove(pins[i].id),
                ),
            ],
          ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.number,
    required this.pin,
    required this.selected,
    required this.onEdit,
    required this.onRemove,
  });

  final int number;
  final PalmMolePin pin;
  final bool selected;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onEdit,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          PalmMoleDot(
            number: number,
            tone: pin.tone,
            selected: selected,
            diameter: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nốt số $number',
                  style: HeritageText.sans(
                    size: 13,
                    weight: 700,
                    color: HeritageColors.ritualTitle,
                  ),
                ),
                Text(
                  pin.summary,
                  style: HeritageText.sans(
                    size: 11,
                    color: HeritageColors.ritualText,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Sửa nốt số $number',
            onPressed: onEdit,
            icon: const Icon(
              Icons.tune_rounded,
              size: 20,
              color: HeritageColors.ritualGoldSoft,
            ),
          ),
          IconButton(
            tooltip: 'Xóa nốt số $number',
            onPressed: onRemove,
            icon: const Icon(
              Icons.close_rounded,
              size: 20,
              color: HeritageColors.ritualDanger,
            ),
          ),
        ],
      ),
    ),
  );
}
