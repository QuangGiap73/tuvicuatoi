import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_room_rating.dart';
import '../../state/pt_hub_state.dart';
import '../providers/pt_analysis_provider.dart';
import '../providers/pt_rooms_provider.dart';
import 'pt_analysis_status.dart';
import 'pt_house_sheet.dart';
import 'pt_room_badges.dart';

/// Đánh giá phòng theo góc đang xem (tính tại máy theo tinh bàn của nhà).
/// Chưa có tinh bàn thì hiện trạng thái tải / lỗi.
class PtRoomResult extends ConsumerWidget {
  const PtRoomResult({required this.mode, super.key});

  final PtViewMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysis = ref.watch(ptAnalysisProvider.select((s) => s.analysis));
    if (analysis == null) return PtAnalysisStatusLine(mode: mode);
    final room = ref.watch(ptRoomsProvider.select((s) => s.selected));
    final locked = ref.watch(ptRoomsProvider.select((s) => s.lockedDegree));
    final degree = ref.watch(ptRoomDegreeProvider);
    final result = ptEvaluateRoom(
      roomType: room,
      degree: degree,
      analysis: analysis,
    );
    if (result == null) return const SizedBox.shrink();

    final name = result.meta.name;
    final researcher = mode == PtViewMode.researcher;
    final isLocked = locked != null && (locked - degree).abs() < 0.1;
    final rotation = result.rotation;

    return Container(
      key: const ValueKey('pt-room-result'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: HeritageColors.silkIvory,
        border: Border.all(color: HeritageColors.gold),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isLocked
                ? 'Kết quả đã chốt · $name'
                : 'Xem trước theo góc đang chọn · $name',
            style: HeritageText.sans(
              size: 10.5,
              weight: 700,
              color: HeritageColors.inkLabel,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            result.headline,
            style: HeritageText.serif(size: 16, height: 1.3),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              PtRatingBadge(rating: result.rating),
              if (result.isCompatibleWithAge case final fit?)
                PtAgeBadge(fit: fit, short: false),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            researcher ? result.researcherSummary : result.friendlySummary,
            style: HeritageText.sans(size: 12, height: 1.55),
          ),
          if (rotation != null) ...[
            const SizedBox(height: 10),
            _Rotation(
              title: researcher
                  ? 'Phương án xoay gần nhất về 4 phương Cát:'
                  : 'Gợi ý góc xoay hợp tuổi gần nhất:',
              text: researcher
                  ? '${rotation.label} (cung ${rotation.palace}).'
                  : rotation.label,
            ),
          ],
          const SizedBox(height: 10),
          Text(
            researcher
                ? 'Giải pháp điều hòa thực tế cho $name:'
                : 'Gợi ý bố trí nhẹ nhàng, không cần đập sửa:',
            style: HeritageText.sans(
              size: 12,
              weight: 700,
              color: HeritageColors.crimson,
              height: 1.4,
            ),
          ),
          for (final tip in result.tips) _Bullet(tip),
          if (result.duNien == null) ...[
            const SizedBox(height: 4),
            _AddBirth(
              onTap: () => showPtHouseSheet(context, ref, onSaved: () {}),
            ),
          ],
          if (!isLocked) ...[
            const SizedBox(height: 10),
            Text(
              'Hãy bấm “Chốt hướng cho $name” để lưu vào bảng tổng hợp và gửi '
              'kèm sang mục Tư Vấn Nhà Ở.',
              style: HeritageText.sans(
                size: 11,
                color: HeritageColors.inkMuted,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Rotation extends StatelessWidget {
  const _Rotation({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
    decoration: BoxDecoration(
      color: const Color(0xFFFAF2E0),
      border: Border.all(color: const Color(0xFFD8C299)),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: HeritageText.sans(
            size: 11,
            weight: 700,
            color: HeritageColors.inkLabel,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          text,
          style: HeritageText.sans(size: 12, weight: 600, height: 1.45),
        ),
      ],
    ),
  );
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('•  ', style: HeritageText.sans(size: 12, height: 1.5)),
        Expanded(
          child: Text(text, style: HeritageText.sans(size: 12, height: 1.5)),
        ),
      ],
    ),
  );
}

/// Chưa có ngày sinh: mở bảng "Thông tin nhà" ngay tại đây.
class _AddBirth extends StatelessWidget {
  const _AddBirth({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        alignment: Alignment.centerLeft,
        child: Text(
          'Thêm ngày sinh để xem hợp tuổi →',
          style: HeritageText.sans(
            size: 12,
            weight: 700,
            color: HeritageColors.crimson,
          ),
        ),
      ),
    ),
  );
}
