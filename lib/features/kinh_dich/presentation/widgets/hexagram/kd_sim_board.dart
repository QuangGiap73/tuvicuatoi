import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/hexagram_glyph.dart';
import '../../../domain/kd_hexagram.dart';
import '../../providers/kd_hexagram_sim_provider.dart';

/// Đầu màn chi tiết quẻ: tên quẻ và 6 hào lớn. Chạm một hào để bật / tắt "động",
/// quẻ đích hiện tức thì ở khối bên dưới.
class KdSimBoard extends ConsumerWidget {
  const KdSimBoard({required this.hexagram, super.key});

  final KdHexagram hexagram;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moving = ref.watch(kdHexagramSimProvider(hexagram.id));
    final palace = hexagram.palace;
    return HeritageFrame(
      fillWidth: true,
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'QUẺ #${hexagram.id} · ${hexagram.trigramLabel.toUpperCase()}',
            style: HeritageText.sans(
              size: 11.5,
              weight: 700,
              color: HeritageColors.bronze,
              letterSpacing: .8,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hexagram.hanVietName,
            style: HeritageText.serif(size: 20, height: 1.25),
          ),
          if (hexagram.hanzi.isNotEmpty || palace != null) ...[
            const SizedBox(height: 2),
            Text(
              [
                if (hexagram.hanzi.isNotEmpty) hexagram.hanzi,
                if (palace != null)
                  'Cung ${palace.name} (${palace.element}) · ${palace.position}',
              ].join(' · '),
              style: HeritageText.sans(
                size: 12,
                color: HeritageColors.inkMuted,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Chạm một hào để bật / tắt hào động',
                  style: HeritageText.sans(
                    size: 12,
                    color: HeritageColors.inkLabel,
                  ),
                ),
              ),
              if (moving.isNotEmpty)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: ref
                      .read(kdHexagramSimProvider(hexagram.id).notifier)
                      .clear,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 10,
                    ),
                    child: Text(
                      'Bỏ hết',
                      style: HeritageText.sans(
                        size: 12,
                        weight: 700,
                        color: HeritageColors.crimson,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (var line = 6; line >= 1; line--)
            _LineRow(
              line: line,
              yang: hexagram.bits[line - 1] == '1',
              moving: moving.contains(line),
              onTap: () => ref
                  .read(kdHexagramSimProvider(hexagram.id).notifier)
                  .toggle(line),
            ),
        ],
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({
    required this.line,
    required this.yang,
    required this.moving,
    required this.onTap,
  });

  final int line;
  final bool yang;
  final bool moving;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = moving ? HeritageColors.crimson : HeritageColors.ink;
    final state = moving ? '${yang ? '○' : '×'} Động' : 'Tĩnh';
    return Semantics(
      button: true,
      toggled: moving,
      label: 'Hào $line, ${yang ? 'dương' : 'âm'}, ${moving ? 'động' : 'tĩnh'}',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: moving
                  ? const [Color(0xFFFBE9E3), Color(0xFFF2CFC4)]
                  : const [Color(0xFFFFFBF0), Color(0xFFF3E2BA)],
            ),
            border: Border.all(
              color: moving
                  ? HeritageColors.crimson.withValues(alpha: .55)
                  : HeritageColors.gold.withValues(alpha: .8),
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 54,
                child: Text(
                  'Hào $line',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HeritageText.sans(
                    size: 12.5,
                    weight: 700,
                    color: color,
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: LayoutBuilder(
                    builder: (_, box) => YaoBar(
                      yao: YaoMark(isYang: yang, isMoving: false),
                      color: color,
                      width: box.maxWidth.clamp(30, 150).toDouble(),
                      height: 7,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 60,
                child: Text(
                  state,
                  maxLines: 1,
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: HeritageText.sans(
                    size: 12,
                    weight: 700,
                    color: moving
                        ? HeritageColors.crimson
                        : HeritageColors.inkMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
