import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_compass.dart';
import '../../domain/pt_format.dart';
import '../../domain/pt_room_meta.dart';
import '../providers/pt_analysis_provider.dart';
import '../providers/pt_hub_provider.dart';
import '../providers/pt_loan_dau_provider.dart';
import '../providers/pt_rooms_provider.dart';
import 'pt_advisor_card.dart';
import 'pt_house_sheet.dart';

/// Những gì sẽ gửi kèm bài tư vấn: hướng nhà, số đo phòng, lỗi đã tích và gia
/// chủ. Bấm một dòng để bổ sung.
class PtAdvisorContext extends ConsumerWidget {
  const PtAdvisorContext({
    required this.onLakinh,
    required this.onRooms,
    required this.onIssues,
    super.key,
  });

  /// Sang phần La Kinh / Đo từng phòng / 12 Lỗi.
  final VoidCallback onLakinh;
  final VoidCallback onRooms;
  final VoidCallback onIssues;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facing = ref.watch(ptMeasureProvider.select((s) => s.facingDeg));
    final locked = ref.watch(ptRoomsProvider.select((s) => s.locked));
    final issues = ref.watch(ptLoanDauProvider.select((s) => s.length));
    final (birth, gender) = ref.watch(
      ptProfileProvider.select((p) => (p.birth, p.gender)),
    );
    final rooms = [
      for (final room in PtRoomType.values)
        if (locked[room] case final degree?)
          '${room.meta.name} ${PtCompassReading.at(degree).facing.direction} '
              '${ptFormatDeg(degree)}°',
    ];
    final owner = birth != null && gender != null;

    return PtAdvisorCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Thông tin gửi kèm',
            style: ptAdvisorBody(weight: 700, color: HeritageColors.crimson),
          ),
          const SizedBox(height: 4),
          _Row(
            key: const ValueKey('pt-context-facing'),
            icon: Icons.explore_outlined,
            label: 'Hướng nhà',
            value:
                '${PtCompassReading.at(facing).facing.direction} '
                '(${ptFormatDeg(facing)}°)',
            onTap: onLakinh,
          ),
          _Row(
            key: const ValueKey('pt-context-rooms'),
            icon: Icons.meeting_room_outlined,
            label: 'Số đo phòng · ${rooms.length}/${PtRoomType.values.length}',
            value: rooms.isEmpty
                ? 'Chưa đo. Đo thêm để bài sát thực tế căn nhà hơn.'
                : rooms.join(' · '),
            missing: rooms.isEmpty,
            onTap: onRooms,
          ),
          _Row(
            key: const ValueKey('pt-context-issues'),
            icon: Icons.checklist_rounded,
            label: 'Lỗi bố cục',
            value: issues == 0 ? 'Chưa tích lỗi nào' : '$issues lỗi đã tích',
            onTap: onIssues,
          ),
          _Row(
            key: const ValueKey('pt-context-owner'),
            icon: Icons.person_outline_rounded,
            label: 'Gia chủ',
            value: owner
                ? '${birth.display} · ${gender.label}'
                : 'Chưa có ngày sinh: bài không xét hợp tuổi.',
            missing: !owner,
            onTap: () => showPtHouseSheet(context, ref, onSaved: () {}),
            last: true,
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.missing = false,
    this.last = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  /// Còn thiếu: tô đỏ để người dùng biết nên bổ sung.
  final bool missing;
  final bool last;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$label: $value',
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: last
            ? null
            : BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: HeritageColors.gold.withValues(alpha: .4),
                  ),
                ),
              ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: HeritageColors.bronze),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: ptAdvisorBody(
                      size: 11,
                      color: HeritageColors.inkMuted,
                    ),
                  ),
                  Text(
                    value,
                    style: ptAdvisorBody(
                      weight: 500,
                      color: missing
                          ? HeritageColors.crimson
                          : HeritageColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: HeritageColors.bronze,
            ),
          ],
        ),
      ),
    ),
  );
}
