import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../domain/pt_analysis.dart';
import '../../domain/pt_map_advice.dart';
import '../../domain/pt_map_texts.dart';
import '../../state/pt_hub_state.dart';
import '../providers/pt_analysis_provider.dart';
import '../providers/pt_hub_provider.dart';
import '../providers/pt_map_provider.dart';
import 'pt_analysis_status.dart';
import 'pt_house_sheet.dart';
import 'pt_map_detail.dart';
import 'pt_map_grid.dart';
import 'pt_map_notes.dart';
import 'pt_map_summary.dart';

/// Phần 2 — Bản Đồ 9 Góc: tóm tắt, lưới 3×3 chạm xem chi tiết, khối học
/// thuật (Chuyên sâu), gợi ý sắp xếp và nút sang phần đo từng phòng. Toàn bộ
/// số liệu lấy từ kết quả `analyze` đang có.
class PtPartMap extends ConsumerWidget {
  const PtPartMap({required this.onNext, super.key});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(ptAnalysisProvider);
    final settings = ref.watch(ptViewSettingsProvider);
    final researcher = settings.mode == PtViewMode.researcher;
    final analysis = state.analysis;

    final next = HeritageCapsButton(
      label: 'Đo La Bàn Từng Phòng Riêng →',
      expand: true,
      shrinkLabel: true,
      onPressed: onNext,
    );

    if (analysis == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PtAnalysisStatusLine(mode: settings.mode),
          const SizedBox(height: 18),
          next,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Đang tính lại: giữ bản đồ cũ, chỉ báo một dòng phía trên.
        if (state.isLoading) ...[
          PtAnalysisStatusLine(mode: settings.mode),
          const SizedBox(height: 10),
        ],
        ..._body(context, ref, analysis, settings, researcher),
        const SizedBox(height: 18),
        next,
      ],
    );
  }

  List<Widget> _body(
    BuildContext context,
    WidgetRef ref,
    PtAnalysis analysis,
    PtViewSettings settings,
    bool researcher,
  ) {
    final picked = ref.watch(ptMapSelectionProvider);
    final selected = picked ?? analysis.huyenKhong.compass.facing.palace;
    final northTop = settings.orientation == PtOrientation.northTop;
    final advice = ptMapAdvice(analysis, researcher: researcher);
    final buildYear = ref.watch(ptProfileProvider.select((p) => p.buildYear));
    return [
      PtMapSummary(
        analysis: analysis,
        buildYear: buildYear,
        researcher: researcher,
        onEnterBirth: () => showPtHouseSheet(context, ref, onSaved: () {}),
      ),
      const SizedBox(height: 12),
      Text(
        northTop
            ? 'Trên = Bắc · Dưới = Nam · Chạm ô xem chi tiết'
            : 'Trên = Nam · Dưới = Bắc · Chạm ô xem chi tiết',
        style: HeritageText.sans(
          size: 10.5,
          weight: 600,
          color: HeritageColors.inkLabel,
        ),
      ),
      if (researcher) ...[
        const SizedBox(height: 2),
        Text(
          'S = Sơn tinh · V = Vận tinh · H = Hướng tinh · LN = Lưu niên ${analysis.luuNien.solarYear}',
          style: HeritageText.sans(size: 10.5, color: HeritageColors.crimson),
        ),
      ],
      const SizedBox(height: 8),
      PtMapGrid(
        analysis: analysis,
        researcher: researcher,
        northTop: northTop,
        selected: selected,
        onSelect: ref.read(ptMapSelectionProvider.notifier).select,
      ),
      const SizedBox(height: 10),
      PtMapDetail(analysis: analysis, palace: selected, researcher: researcher),
      if (researcher) ...[
        const SizedBox(height: 12),
        PtMapScholarPanel(analysis: analysis),
      ],
      if (advice.isNotEmpty) ...[
        const SizedBox(height: 12),
        PtMapAdviceCard(
          title: researcher ? ptMapAdviceTitle : ptMapQuickTitle,
          items: advice,
        ),
      ],
    ];
  }
}
