import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../state/pt_hub_state.dart';
import '../providers/pt_hub_provider.dart';
import '../providers/pt_analysis_provider.dart';
import '../widgets/pt_analysis_status.dart';
import '../widgets/pt_hub_header.dart';
import '../widgets/pt_part_advisor.dart';
import '../widgets/pt_part_issues.dart';
import '../widgets/pt_part_lakinh.dart';
import '../widgets/pt_part_map.dart';
import '../widgets/pt_part_nav.dart';
import '../widgets/pt_part_rooms.dart';
import '../widgets/pt_view_toggles.dart';

/// Phong Thủy (Đo Nhà): 5 phần như bản web — La Kinh · Bản Đồ 9 Góc · Đo Từng
/// Phòng · 12 Lỗi · Tư Vấn. Khách chưa đăng nhập dùng được các phần miễn phí;
/// đăng nhập khi nhận tư vấn AI (tốn Xu).
class PtHubPage extends ConsumerStatefulWidget {
  const PtHubPage({this.initialPart = PtHubPart.lakinh, super.key});

  /// Phần mở đầu (từ đường dẫn `?part=`). Chỉ có hiệu lực lúc vào trang.
  final PtHubPart initialPart;

  @override
  ConsumerState<PtHubPage> createState() => _PtHubPageState();
}

class _PtHubPageState extends ConsumerState<PtHubPage> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Sang phần khác thì luôn bắt đầu từ đầu trang.
  void _toTop() {
    if (_scroll.hasClients && _scroll.offset > 0) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = ptHubPartProvider(widget.initialPart);
    final part = ref.watch(provider);
    final mode = ref.watch(ptViewSettingsProvider.select((s) => s.mode));
    ref.listen(provider, (_, _) => _toTop());
    // Điểm ở đầu trang theo kết quả phân tích của cả ngôi nhà.
    final chip = ref.watch(
      ptAnalysisProvider.select((s) => ptScoreChipData(s, mode)),
    );

    void select(PtHubPart p) => ref.read(provider.notifier).select(p);
    final atStart = part == widget.initialPart;
    // Đang ở phần người dùng đã bấm sang thì quay lại phần mở đầu; chỉ rời
    // trang khi đã ở phần mở đầu.
    void back() {
      if (!atStart) {
        select(widget.initialPart);
      } else {
        context.canPop() ? context.pop() : context.go(AppRoute.home);
      }
    }

    return PopScope(
      canPop: atStart,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back();
      },
      child: HeritageScaffold(
        title: 'Phong Thủy',
        onBack: back,
        body: SingleChildScrollView(
          controller: _scroll,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
          child: RepaintBoundary(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PtHubHeader(
                  part: part,
                  mode: mode,
                  score: chip?.$1,
                  scoreSuffix: chip?.$2,
                ),
                const SizedBox(height: 12),
                PtPartNav(selected: part, onSelect: select),
                if (part.hasOrientation || part.hasViewMode) ...[
                  const SizedBox(height: 10),
                  PtViewToggles(part: part),
                ],
                const SizedBox(height: 14),
                switch (part) {
                  PtHubPart.lakinh => PtPartLakinh(
                    onNext: () => select(PtHubPart.cuuCung),
                  ),
                  PtHubPart.cuuCung => PtPartMap(
                    onNext: () => select(PtHubPart.rooms),
                  ),
                  PtHubPart.rooms => PtPartRooms(
                    onNext: () => select(PtHubPart.advisor),
                  ),
                  PtHubPart.loanDau => PtPartIssues(
                    onNext: () => select(PtHubPart.advisor),
                  ),
                  PtHubPart.advisor => PtPartAdvisor(
                    onLakinh: () => select(PtHubPart.lakinh),
                    onRooms: () => select(PtHubPart.rooms),
                    onIssues: () => select(PtHubPart.loanDau),
                  ),
                },
              ],
            ),
          ),
        ),
      ),
    );
  }
}
