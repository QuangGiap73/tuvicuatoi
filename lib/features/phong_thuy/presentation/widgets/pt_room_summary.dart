import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../domain/pt_analysis.dart';
import '../../domain/pt_compass.dart';
import '../../domain/pt_format.dart';
import '../../domain/pt_room_meta.dart';
import '../../domain/pt_room_rating.dart';
import '../../state/pt_hub_state.dart';
import '../providers/pt_analysis_provider.dart';
import '../providers/pt_rooms_provider.dart';
import 'pt_room_badges.dart';

/// Bảng tổng hợp các phòng đã chốt; bấm một dòng để mở lại phòng đó.
class PtRoomSummary extends ConsumerWidget {
  const PtRoomSummary({
    required this.mode,
    required this.onPick,
    required this.onAdvisor,
    super.key,
  });

  final PtViewMode mode;
  final ValueChanged<PtRoomType> onPick;
  final VoidCallback onAdvisor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locked = ref.watch(ptRoomsProvider.select((s) => s.locked));
    final analysis = ref.watch(ptAnalysisProvider.select((s) => s.analysis));
    final done = [
      for (final room in PtRoomType.values)
        if (locked[room] case final degree?) (room, degree),
    ];
    final items = [
      for (final (room, degree) in done)
        '${room.meta.name} ${ptFormatDeg(degree)}°',
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          done.isEmpty
              ? 'Bảng tổng hợp các phòng đã đo (0/${PtRoomType.values.length} phòng)'
              : 'Đã đo ${done.length}/${PtRoomType.values.length} phòng: $items',
          key: const ValueKey('pt-room-summary-title'),
          style: HeritageText.sans(size: 12, weight: 700, height: 1.45),
        ),
        const SizedBox(height: 8),
        if (done.isEmpty)
          Text(
            'Chưa chốt số đo phòng nào. Chọn từng phòng phía trên, xoay la bàn '
            'và bấm Chốt hướng để tổng hợp toàn bộ căn nhà trước khi nhận tư '
            'vấn.',
            style: HeritageText.sans(
              size: 12,
              color: HeritageColors.inkMuted,
              height: 1.5,
            ),
          )
        else ...[
          for (final (room, degree) in done) ...[
            _Row(
              room: room,
              degree: degree,
              analysis: analysis,
              researcher: mode == PtViewMode.researcher,
              onTap: () => onPick(room),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 4),
          HeritageCapsButton(
            label: 'Xem tư vấn chi tiết theo ${done.length} phòng đã đo →',
            expand: true,
            shrinkLabel: true,
            onPressed: onAdvisor,
          ),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.room,
    required this.degree,
    required this.analysis,
    required this.researcher,
    required this.onTap,
  });

  final PtRoomType room;
  final double degree;
  final PtAnalysis? analysis;
  final bool researcher;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reading = PtCompassReading.at(degree);
    final result = analysis == null
        ? null
        : ptEvaluateRoom(roomType: room, degree: degree, analysis: analysis!);
    final meta = result == null
        ? null
        : result.rotation?.label ??
              (researcher
                  ? [
                      'Sơn ${result.reading.facing.name}',
                      ?result.duNien?.name,
                    ].join(' · ')
                  : result.headline);

    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('pt-room-row-${room.api}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: HeritageColors.silkIvory,
            border: Border.all(color: HeritageColors.gold),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${room.meta.name} · ${reading.facing.direction} '
                '(${ptFormatDeg(degree)}°)',
                style: HeritageText.sans(size: 12, weight: 700),
              ),
              if (meta != null) ...[
                const SizedBox(height: 2),
                Text(
                  meta,
                  style: HeritageText.sans(
                    size: 11,
                    color: HeritageColors.inkMuted,
                    height: 1.4,
                  ),
                ),
              ],
              if (result != null) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    PtRatingBadge(rating: result.rating),
                    if (result.isCompatibleWithAge case final fit?)
                      PtAgeBadge(fit: fit, short: true),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
