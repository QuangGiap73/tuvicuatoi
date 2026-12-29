import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_seal.dart';
import '../../domain/saved_chart.dart';
import '../controllers/my_charts_controller.dart';
import 'somenh_chart_actions.dart';

/// Thẻ một lá số Tử Vi trong Kho Lưu Trữ.
class SoMenhChartTile extends ConsumerWidget {
  const SoMenhChartTile({required this.chart, super.key});
  final SavedChart chart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sub = [
      chart.solarDate,
      chart.menh,
    ].where((e) => e != null && e.trim().isNotEmpty).join(' · ');
    final badge = chart.element;
    final deleting = ref.watch(
      myChartsControllerProvider.select((s) => s.deletingId == chart.id),
    );
    return RepaintBoundary(
      child: Opacity(
        opacity: deleting ? .5 : 1,
        child: GestureDetector(
          onLongPress: deleting
              ? null
              : () => SoMenhChartActions.showMenu(context, ref, chart),
          child: HeritageFrame(
            style: HeritageFrameStyle.cardCompact,
            fillWidth: true,
            padding: const EdgeInsets.fromLTRB(22, 14, 18, 16),
            onTap: deleting
                ? null
                : () => SoMenhChartActions.open(context, ref, chart),
            child: Row(
              children: [
                const HeritageSeal(icon: HeritageIcons.pillarTuvi, size: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        chart.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HeritageText.serif(size: 12, height: 1.25),
                      ),
                      if (sub.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HeritageText.sans(
                            size: 10,
                            weight: 400,
                            color: HeritageColors.inkMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (badge.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  _Badge(badge),
                ],
                const SizedBox(width: 6),
                const HeritageIcon(
                  HeritageIcons.chevronRight,
                  size: 13,
                  color: HeritageColors.bronze,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFBF0), Color(0xFFF3E2BA)],
      ),
      border: Border.all(color: const Color(0xB3C9A35B)),
    ),
    child: Text(
      text,
      style: HeritageText.sans(
        size: 9.5,
        weight: 700,
        color: HeritageColors.crimson,
      ),
    ),
  );
}
