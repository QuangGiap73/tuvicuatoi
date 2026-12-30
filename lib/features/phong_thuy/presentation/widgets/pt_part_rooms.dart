import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/pt_room_meta.dart';
import '../providers/pt_hub_provider.dart';
import '../providers/pt_rooms_provider.dart';
import '../providers/pt_sensor_provider.dart';
import 'pt_room_measure.dart';
import 'pt_room_result.dart';
import 'pt_room_selector.dart';
import 'pt_room_summary.dart';

/// Phần 3 — Phòng · Đo riêng: chọn phòng, đo, xem đánh giá và bảng tổng hợp.
/// Số đo phòng không làm đổi hướng nhà; các widget con tự theo dõi phần dữ
/// liệu của mình nên kéo la bàn không dựng lại cả phần.
class PtPartRooms extends ConsumerStatefulWidget {
  const PtPartRooms({required this.onNext, super.key});

  /// Sang phần Tư Vấn.
  final VoidCallback onNext;

  @override
  ConsumerState<PtPartRooms> createState() => _PtPartRoomsState();
}

class _PtPartRoomsState extends ConsumerState<PtPartRooms> {
  final _top = GlobalKey();

  void _pick(PtRoomType room) {
    FocusManager.instance.primaryFocus?.unfocus();
    ref.read(ptRoomSensorProvider.notifier).stop();
    ref.read(ptRoomsProvider.notifier).select(room);
  }

  /// Bấm dòng ở bảng tổng hợp (cuối trang): mở phòng đó và cuộn lên chỗ đo.
  void _reopen(PtRoomType room) {
    _pick(room);
    final target = _top.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(ptViewSettingsProvider.select((s) => s.mode));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PtRoomSelector(key: _top, onPick: _pick),
        const SizedBox(height: 14),
        // Kéo la bàn chỉ vẽ lại hai khối này, không vẽ lại cả trang dài.
        const RepaintBoundary(child: PtRoomMeasureCard()),
        const SizedBox(height: 14),
        RepaintBoundary(child: PtRoomResult(mode: mode)),
        const SizedBox(height: 18),
        PtRoomSummary(mode: mode, onPick: _reopen, onAdvisor: widget.onNext),
      ],
    );
  }
}
