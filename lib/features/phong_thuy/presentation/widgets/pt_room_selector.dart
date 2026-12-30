import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_compass.dart';
import '../../domain/pt_format.dart';
import '../../domain/pt_room_meta.dart';
import '../providers/pt_hub_provider.dart';
import '../providers/pt_rooms_provider.dart';

/// Đầu phần Đo từng phòng: tiêu đề, hướng nhà đang dùng, số phòng đã đo và
/// năm ô chọn phòng (bàn thờ chiếm cả hàng).
class PtRoomSelector extends ConsumerWidget {
  const PtRoomSelector({required this.onPick, super.key});

  final ValueChanged<PtRoomType> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facing = ref.watch(ptMeasureProvider.select((s) => s.facingDeg));
    final selected = ref.watch(ptRoomsProvider.select((s) => s.selected));
    final locked = ref.watch(ptRoomsProvider.select((s) => s.locked));
    final house = PtCompassReading.at(facing);

    Widget tile(PtRoomType room) => _RoomTile(
      room: room,
      selected: room == selected,
      lockedDegree: locked[room],
      onTap: () => onPick(room),
    );

    const rooms = PtRoomType.values;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Đo La Bàn & Đánh Giá Từng Phòng Riêng Biệt',
          style: HeritageText.serif(
            size: 16,
            color: HeritageColors.crimson,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Đứng trực tiếp tại từng phòng để đo hướng riêng. Việc đo phòng '
          'không làm thay đổi Hướng nhà chính đã chốt '
          '(${house.facing.direction} · ${ptFormatDeg(house.normalizedDeg)}°).',
          style: HeritageText.sans(
            size: 12,
            color: HeritageColors.inkMuted,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF2E0),
              border: Border.all(color: HeritageColors.gold),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Đã đo ${locked.length}/${rooms.length} phòng',
              style: HeritageText.sans(
                size: 11,
                weight: 700,
                color: HeritageColors.inkLabel,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < rooms.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 8),
          if (i + 1 < rooms.length)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: tile(rooms[i])),
                  const SizedBox(width: 8),
                  Expanded(child: tile(rooms[i + 1])),
                ],
              ),
            )
          else
            tile(rooms[i]),
        ],
      ],
    );
  }
}

class _RoomTile extends StatelessWidget {
  const _RoomTile({
    required this.room,
    required this.selected,
    required this.lockedDegree,
    required this.onTap,
  });

  final PtRoomType room;
  final bool selected;
  final double? lockedDegree;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final degree = lockedDegree;
    final done = degree != null;
    final status = done ? 'Đã chốt · ${ptFormatDeg(degree)}°' : 'Chưa đo';
    final background = selected
        ? HeritageColors.crimson
        : done
        ? const Color(0xFFF5E7C9)
        : HeritageColors.silkIvory;
    return Semantics(
      button: true,
      selected: selected,
      label: '${room.meta.name}, $status',
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('pt-room-${room.api}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
          decoration: BoxDecoration(
            color: background,
            border: Border.all(
              color: selected ? HeritageColors.crimson : HeritageColors.gold,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      room.meta.name,
                      style: HeritageText.sans(
                        size: 12,
                        weight: 700,
                        color: selected
                            ? HeritageColors.onCrimson
                            : HeritageColors.ink,
                      ),
                    ),
                  ),
                  if (done)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: selected
                          ? HeritageColors.goldHighlight
                          : HeritageColors.crimson,
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                status,
                style: HeritageText.sans(
                  size: 10.5,
                  weight: 600,
                  color: selected
                      ? HeritageColors.goldHighlight
                      : done
                      ? HeritageColors.crimson
                      : HeritageColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
