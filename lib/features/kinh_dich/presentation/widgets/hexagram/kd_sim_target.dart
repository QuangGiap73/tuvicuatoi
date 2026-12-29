import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_router.dart';
import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/hexagram_glyph.dart';
import '../../../domain/kd_hexagram.dart';
import '../../../domain/kd_hexagram_index.dart';
import '../../../domain/kd_library.dart';
import '../../providers/kd_hexagram_sim_provider.dart';
import '../library/kd_hexagram_card.dart';

/// Quẻ đích khi các hào đã bật động biến đổi (Biến quái), tính trên máy.
class KdSimTarget extends ConsumerWidget {
  const KdSimTarget({required this.hexagram, required this.index, super.key});

  final KdHexagram hexagram;
  final KdHexagramIndex index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moving = ref.watch(kdHexagramSimProvider(hexagram.id));
    final target = kdSimulatedTarget(index, hexagram, moving);
    final sorted = [...moving]..sort();
    final title = moving.isEmpty
        ? 'QUẺ TĨNH'
        : 'BIẾN THÀNH QUẺ ĐÍCH (${moving.length} HÀO ĐỘNG)';
    return HeritageFrame(
      style: HeritageFrameStyle.cardCompact,
      fillWidth: true,
      padding: const EdgeInsets.fromLTRB(22, 14, 18, 14),
      onTap: target == null
          ? null
          : () => context.push(AppRoute.kinhDichHexagram(target.id)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: HeritageText.sans(
                    size: 11,
                    weight: 700,
                    color: HeritageColors.bronze,
                    letterSpacing: .6,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                if (target == null)
                  Text(
                    'Chưa có hào động. Chạm các hào ở trên để xem quẻ biến.',
                    style: HeritageText.sans(
                      size: 12.5,
                      color: HeritageColors.inkLabel,
                      height: 1.45,
                    ),
                  )
                else ...[
                  Text(
                    '#${target.id} · ${target.hanVietName}',
                    style: HeritageText.serif(
                      size: 15,
                      color: HeritageColors.crimson,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Hào đang bật: ${sorted.map((l) => 'H$l').join(', ')}'
                    ' · chạm để xem quẻ này',
                    style: HeritageText.sans(
                      size: 12,
                      color: HeritageColors.inkMuted,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (target != null) ...[
            const SizedBox(width: 10),
            ExcludeSemantics(
              child: HexagramGlyph(
                yaos: kdHexagramYaos(target),
                width: 40,
                yaoHeight: 4.5,
                gap: 4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
