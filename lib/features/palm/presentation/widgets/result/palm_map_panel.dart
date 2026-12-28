import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../domain/palm_result.dart';
import '../../../state/palm_result_ui_state.dart';
import '../../providers/palm_result_ui_provider.dart';
import '../ritual/palm_ritual_chip.dart';
import 'palm_compare_view.dart';
import 'palm_hand_map.dart';
import 'palm_map_viewer.dart';

/// Nửa trên của màn kết quả (nền tối): ảnh + 4 đường, nút đổi lớp, chú thích.
class PalmMapPanel extends ConsumerWidget {
  const PalmMapPanel({required this.data, super.key});

  final PalmResultData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dual = ref.watch(
      palmResultUiProvider.select((s) => s.layer == PalmMapLayer.dual),
    );
    return HeritageDarkPanel(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _LayerPills(),
          const SizedBox(height: 14),
          if (dual)
            PalmCompareView(data: data)
          else ...[
            LayoutBuilder(
              builder: (context, box) {
                final map = _Zoomable(data: data);
                final legend = _Legend(data: data);
                // Màn rộng: ảnh bên trái, chú thích bên phải như thiết kế.
                if (box.maxWidth >= 300) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: box.maxWidth * .46, child: map),
                      const SizedBox(width: 14),
                      Expanded(child: legend),
                    ],
                  );
                }
                return Column(
                  children: [map, const SizedBox(height: 12), legend],
                );
              },
            ),
            _LineMeaning(data: data),
            _Facts(data: data),
          ],
        ],
      ),
    );
  }
}

class _LayerPills extends ConsumerWidget {
  const _LayerPills();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layer = ref.watch(palmResultUiProvider.select((s) => s.layer));
    final ui = ref.read(palmResultUiProvider.notifier);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 6,
      children: [
        for (final item in PalmMapLayer.values)
          HeritageCapsButton(
            label: item.label,
            size: HeritageCapsSize.pill,
            fontSize: 10.5,
            horizontalPadding: 14,
            tone: item == layer ? HeritageTone.crimson : HeritageTone.obsidian,
            onPressed: () => ui.setLayer(item),
          ),
      ],
    );
  }
}

/// Chạm ảnh để chọn đường; chạm lần nữa vào nút phóng to để xem lớn.
class _Zoomable extends StatelessWidget {
  const _Zoomable({required this.data});

  final PalmResultData data;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      PalmHandMap(data: data),
      Positioned(
        right: 6,
        bottom: 6,
        child: Semantics(
          button: true,
          label: 'Phóng to ảnh',
          excludeSemantics: true,
          child: GestureDetector(
            onTap: () => showPalmMapViewer(context, data),
            child: Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xAA0C0706),
              ),
              child: const Icon(
                Icons.zoom_out_map_rounded,
                size: 16,
                color: HeritageColors.ritualGoldSoft,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _Legend extends ConsumerWidget {
  const _Legend({required this.data});

  final PalmResultData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final highlight = ref.watch(palmResultUiProvider.select((s) => s.line));
    final ui = ref.read(palmResultUiProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in data.drawLines)
          Semantics(
            button: true,
            selected: highlight == line.code,
            label: '${line.name}: ${line.descriptor}',
            excludeSemantics: true,
            child: InkWell(
              onTap: () => ui.toggleLine(line.code),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: line.color,
                          shape: BoxShape.circle,
                          boxShadow: highlight == line.code
                              ? [
                                  BoxShadow(
                                    color: line.color.withValues(alpha: .7),
                                    blurRadius: 6,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${line.name}: ',
                              style: HeritageText.sans(
                                size: 10.5,
                                weight: 700,
                                color: HeritageColors.ritualTitle,
                              ),
                            ),
                            TextSpan(
                              text: line.descriptor,
                              style: HeritageText.sans(
                                size: 10.5,
                                color:
                                    highlight == null || highlight == line.code
                                    ? HeritageColors.ritualText
                                    : HeritageColors.ritualText.withValues(
                                        alpha: .55,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Ý nghĩa của đường đang sáng (chạm tên đường hoặc chạm vào ảnh).
class _LineMeaning extends ConsumerWidget {
  const _LineMeaning({required this.data});

  final PalmResultData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final highlight = ref.watch(palmResultUiProvider.select((s) => s.line));
    final line = highlight == null
        ? null
        : data.drawLines.where((l) => l.code == highlight).firstOrNull;
    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      alignment: Alignment.topCenter,
      child: line == null || line.meaning.isEmpty
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                '${line.name} — ${line.meaning}',
                style: HeritageText.sans(
                  size: 11,
                  color: HeritageColors.ritualGoldSoft,
                  height: 1.5,
                ),
              ),
            ),
    );
  }
}

/// Tay nào, độ tin cậy của AI: số liệu thật từ máy chủ.
class _Facts extends StatelessWidget {
  const _Facts({required this.data});

  final PalmResultData data;

  @override
  Widget build(BuildContext context) {
    final confidence = (data.analysis.confidence * 100).round();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          if (data.handLabel != null) PalmRitualChip(data.handLabel!),
          if (confidence > 0) PalmRitualChip('Độ tin cậy AI $confidence%'),
        ],
      ),
    );
  }
}
