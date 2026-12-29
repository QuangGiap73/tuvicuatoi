import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../home/domain/home_greeting.dart';
import '../../domain/archive.dart';
import '../controllers/archive_providers.dart';

const _doneGreen = Color(0xFF1E5631);

/// "Hồ Sơ Hợp Nhất": tiến độ x/5 trụ và 5 ô trụ cột. Trụ đã có dữ liệu hiện
/// dấu tích; trụ chưa có hiện lời mời hành động.
class SoMenhProfileCard extends ConsumerWidget {
  const SoMenhProfileCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(
      authControllerProvider.select((s) {
        final user = s.asData?.value?.user;
        return user == null ? 'Bạn' : homeFirstName(user.fullName);
      }),
    );
    final palmScans = ref.watch(savedPalmCountProvider);
    final kdReadings = ref.watch(savedKdCountProvider);
    final connected = connectedPillars(
      savedCharts: ref.watch(savedChartCountProvider),
      palmScans: palmScans,
      kdReadings: kdReadings,
    );
    const total = 5;
    return RepaintBoundary(
      child: HeritageFrame(
        fillWidth: true,
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HỒ SƠ HỢP NHẤT',
                        style: HeritageText.sans(
                          size: 9.5,
                          weight: 700,
                          color: HeritageColors.bronze,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Bản Mệnh Của $name',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HeritageText.serif(size: 14.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                HeritageCapsButton(
                  label: '$connected / $total trụ',
                  size: HeritageCapsSize.pill,
                  fontSize: 10.5,
                  horizontalPadding: 14,
                  onPressed: null,
                  decorative: true,
                ),
              ],
            ),
            const SizedBox(height: 10),
            _ProgressBar(value: connected / total),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final pillar in Pillar.values)
                  _PillarPlaque(
                    pillar: pillar,
                    done: switch (pillar) {
                      Pillar.tuvi => ref.watch(savedChartCountProvider) > 0,
                      Pillar.palm => palmScans > 0,
                      Pillar.kinhDich => kdReadings > 0,
                      _ => false,
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Tiến độ hồ sơ ${(value * 5).round()} trên 5 trụ',
    child: Container(
      height: 8,
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: const Color(0x1F7D1E16),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0x8CC9A35B)),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: value.clamp(0.0, 1.0),
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              gradient: const LinearGradient(
                colors: [Color(0xFF7D1E16), Color(0xFFC9A35B)],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _PillarPlaque extends ConsumerWidget {
  const _PillarPlaque({required this.pillar, required this.done});

  final Pillar pillar;
  final bool done;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = done ? _doneGreen : HeritageColors.crimson;
    return Semantics(
      button: true,
      label: done ? '${pillar.label}, đã có dữ liệu' : pillar.invite,
      excludeSemantics: true,
      child: HeritageFrame(
        style: HeritageFrameStyle.tile,
        shadow: false,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        onTap: () {
          if (!pillar.isAvailable) {
            showComingSoon(context, pillar.label);
            return;
          }
          if (done) {
            ref.read(archiveFilterProvider.notifier).select(switch (pillar) {
              Pillar.palm => ArchiveFilter.palm,
              Pillar.kinhDich => ArchiveFilter.kinhDich,
              _ => ArchiveFilter.tuvi,
            });
          } else {
            context.push(switch (pillar) {
              Pillar.palm => AppRoute.palm,
              Pillar.kinhDich => AppRoute.kinhDich,
              _ => AppRoute.createChart,
            });
          }
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (done) ...[
              Icon(Icons.check_rounded, size: 12, color: color),
              const SizedBox(width: 4),
            ],
            Text(
              done ? pillar.label : '+ ${pillar.invite}',
              style: HeritageText.sans(size: 10.5, weight: 600, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
