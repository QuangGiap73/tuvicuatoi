import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../domain/kd_yarrow.dart';
import '../../providers/kd_cast_provider.dart';
import 'kd_cast_actions.dart';
import 'kd_yarrow_stage.dart';

/// Đại diễn cỏ thi: mỗi hào là một lần chia bó 49 cọng, ba lần biến. Khi đủ 6
/// hào nút chính thành "Lập Lá Quẻ".
class KdYarrowPanel extends ConsumerStatefulWidget {
  const KdYarrowPanel({required this.onSubmit, super.key});

  final VoidCallback onSubmit;

  @override
  ConsumerState<KdYarrowPanel> createState() => _KdYarrowPanelState();
}

class _KdYarrowPanelState extends ConsumerState<KdYarrowPanel>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 2000);

  late final AnimationController _animation;
  late final KdCastController _cast;

  @override
  void initState() {
    super.initState();
    _cast = ref.read(kdCastProvider.notifier);
    _animation = AnimationController(vsync: this, duration: _duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _landed();
      });
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  void _landed() {
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    _cast.land();
  }

  /// Chạm lúc đang chạy: bỏ qua hiệu ứng, hào vẫn được ghi đúng một lần.
  void _skip() {
    if (_animation.isAnimating) _animation.value = 1;
  }

  void _draw() {
    if (_cast.drawYarrow() == null) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _landed();
    } else {
      _animation.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(kdCastProvider);
    return HeritageDarkPanel(
      padding: const EdgeInsets.fromLTRB(2, 4, 2, 2),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'ĐẠI DIỄN CỎ THI · 49 CỌNG CỔ PHÁP',
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 11.5,
                color: HeritageColors.ritualGoldSoft,
                letterSpacing: 1,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            KdYarrowStage(
              animation: _animation,
              draw: s.lastDraw,
              onSkip: s.rolling ? _skip : null,
            ),
            const SizedBox(height: 8),
            _Caption(
              draw: s.lastDraw,
              hasLines: s.lines.isNotEmpty,
              rolling: s.rolling,
            ),
            const SizedBox(height: 10),
            KdCastActions(
              state: s,
              tossLabel: (line) => 'Rút cỏ thi · Hào $line',
              rollingLabel: 'Đang chia bó…',
              onToss: _draw,
              onSubmit: widget.onSubmit,
              onQuickFill: _cast.quickFill,
              onReset: _cast.reset,
            ),
          ],
        ),
      ),
    );
  }
}

/// Dòng giải thích kết quả hào vừa rút: số cọng còn lại ÷ 4.
class _Caption extends StatelessWidget {
  const _Caption({
    required this.draw,
    required this.hasLines,
    required this.rolling,
  });

  final KdYarrowDraw? draw;
  final bool hasLines;
  final bool rolling;

  @override
  Widget build(BuildContext context) {
    final d = draw;
    final String text;
    if (rolling) {
      text = 'Chia bó, đếm theo bốn, rồi rút một cọng… (chạm để bỏ qua)';
    } else if (d != null && hasLines) {
      final counts = d.changes.map((c) => c.removed).join(' + ');
      text =
          'Bỏ $counts cọng, còn ${d.remaining} ÷ 4 = ${d.value}'
          ' · ${kdYarrowKind(d.value)}';
    } else {
      text = 'Mỗi hào là ba lần chia bó. Hào chỉ ghi khi cỏ thi dừng.';
    }
    return Text(
      text,
      textAlign: TextAlign.center,
      style: HeritageText.sans(
        size: 12,
        color: HeritageColors.ritualText,
        height: 1.45,
      ),
    );
  }
}
