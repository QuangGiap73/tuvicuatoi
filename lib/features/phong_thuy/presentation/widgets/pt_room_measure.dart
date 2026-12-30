import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../domain/pt_format.dart';
import '../../domain/pt_room_meta.dart';
import '../providers/pt_rooms_provider.dart';
import '../providers/pt_sensor_provider.dart';
import 'pt_chips.dart';
import 'pt_degree_field.dart';
import 'pt_room_dial.dart';
import 'pt_sensor_card.dart';

/// Đo một phòng: cách cầm máy, la bàn nhỏ, cảm biến, chỉnh tay và nút chốt.
class PtRoomMeasureCard extends ConsumerWidget {
  const PtRoomMeasureCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final room = ref.watch(ptRoomsProvider.select((s) => s.selected));
    final locked = ref.watch(ptRoomsProvider.select((s) => s.lockedDegree));
    final degree = ref.watch(ptRoomDegreeProvider);
    final live = ref.watch(ptRoomSensorProvider.select((s) => s.isLive));
    final rooms = ref.read(ptRoomsProvider.notifier);
    final sensor = ref.read(ptRoomSensorProvider.notifier);
    final meta = room.meta;
    final deg = '${ptFormatDeg(degree)}°';

    // Chỉnh tay thì thôi theo cảm biến.
    void manual(double d) {
      sensor.stop();
      rooms.setDegree(d);
    }

    void lock() {
      // Đang đo thì lấy đúng số cảm biến đang giữ (cảm biến tự rung nhẹ).
      if (live) {
        sensor.lock();
      } else {
        sensor.stop();
        HapticFeedback.mediumImpact();
      }
      rooms.lock();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
          decoration: const BoxDecoration(
            color: Color(0xFFFAF2E0),
            border: Border(
              left: BorderSide(color: HeritageColors.crimson, width: 3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cách đo ${meta.name}:',
                style: HeritageText.sans(
                  size: 12,
                  weight: 700,
                  color: HeritageColors.crimson,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                meta.holdInstruction,
                style: HeritageText.sans(size: 12, height: 1.45),
              ),
            ],
          ),
        ),
        if (meta.magneticNote) ...[
          const SizedBox(height: 8),
          Text(
            'Lưu ý nhỏ: $ptMagneticNote',
            style: HeritageText.sans(
              size: 11,
              color: HeritageColors.inkLabel,
              height: 1.4,
            ),
          ),
        ],
        const SizedBox(height: 12),
        PtRoomDial(
          key: ValueKey('pt-room-dial-${room.api}'),
          degree: degree,
          roomName: meta.name,
          onChanged: manual,
          tracking: live,
        ),
        const SizedBox(height: 10),
        PtSensorCard(
          provider: ptRoomSensorProvider,
          title: 'Đo ${meta.shortName} bằng la bàn điện thoại',
          offMessage:
              'Làm theo cách đo ở trên, giữ máy nằm ngang. Kim la bàn sẽ xoay '
              'theo máy.',
          lockLabel: 'Chốt hướng',
          stableMessage:
              'Đã ổn định ${meta.shortName} ($deg). Bấm Chốt hướng để lưu.',
          measuringMessage:
              'Đang đo ${meta.shortName} ($deg). Giữ máy nằm ngang và yên '
              'khoảng một giây.',
          onLock: lock,
        ),
        const SizedBox(height: 10),
        _ManualBox(room: room, degree: degree, onChanged: manual),
        const SizedBox(height: 10),
        HeritageCapsButton(
          key: const ValueKey('pt-room-lock'),
          label: 'Chốt hướng cho ${meta.name}',
          leading: Icons.lock_outline_rounded,
          expand: true,
          shrinkLabel: true,
          onPressed: lock,
        ),
        if (locked != null) ...[
          const SizedBox(height: 8),
          HeritageCapsButton(
            label: 'Xóa số đo',
            tone: HeritageTone.gold,
            leading: Icons.delete_outline_rounded,
            expand: true,
            shrinkLabel: true,
            onPressed: () {
              sensor.stop();
              rooms.clear();
            },
          ),
        ],
      ],
    );
  }
}

/// Khối "Chỉnh tay số độ": ô nhập, thanh trượt và 8 hướng (4 × 2).
class _ManualBox extends StatelessWidget {
  const _ManualBox({
    required this.room,
    required this.degree,
    required this.onChanged,
  });

  final PtRoomType room;
  final double degree;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: HeritageColors.silkIvory,
        border: Border.all(color: HeritageColors.gold),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Chỉnh tay số độ (${room.meta.shortName})',
                  style: HeritageText.sans(size: 12, weight: 700),
                ),
              ),
              const SizedBox(width: 8),
              PtDegreeField(
                // Đổi phòng thì ô mới, không mang chữ đang gõ dở sang.
                key: ValueKey('pt-room-field-${room.api}'),
                deg: degree,
                onChanged: onChanged,
                liveCommit: true,
                width: 76,
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: HeritageColors.crimson,
              inactiveTrackColor: HeritageColors.gold.withValues(alpha: 0.4),
              thumbColor: HeritageColors.crimson,
              overlayColor: HeritageColors.crimson.withValues(alpha: 0.12),
            ),
            child: Semantics(
              label: 'Thanh trượt góc la bàn cho ${room.meta.name}',
              child: Slider(
                value: degree.clamp(0, 359.5),
                max: 359.5,
                onChanged: (v) => onChanged((v * 2).round() / 2),
              ),
            ),
          ),
          PtChipRows(
            perRow: 4,
            children: [
              for (var i = 0; i < ptEightDirections.length; i++)
                PtDirectionChip(
                  // Bốn hướng chính ghi đủ tên, bốn hướng phụ viết tắt.
                  label:
                      '${i.isEven ? ptEightDirections[i].$1 : ptDirectionShort[i]} '
                      '${ptEightDirections[i].$2}°',
                  semantic:
                      '${ptEightDirections[i].$1} (${ptEightDirections[i].$2}°)',
                  selected: (degree - ptEightDirections[i].$2).abs() < 0.3,
                  onTap: () => onChanged(ptEightDirections[i].$2.toDouble()),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
