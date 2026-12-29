import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../domain/kd_coin_toss.dart';
import '../../providers/kd_cast_provider.dart';
import 'kd_cast_actions.dart';
import 'kd_coin_face.dart';

/// Ba đồng xu, nút tung và lối "Gieo nhanh 6 hào". Khi đủ 6 hào, nút chính
/// thành "Lập Lá Quẻ".
class KdCoinPanel extends ConsumerStatefulWidget {
  const KdCoinPanel({required this.onSubmit, super.key});

  /// Bấm "Lập Lá Quẻ" khi đủ 6 hào.
  final VoidCallback onSubmit;

  @override
  ConsumerState<KdCoinPanel> createState() => _KdCoinPanelState();
}

class _KdCoinPanelState extends ConsumerState<KdCoinPanel>
    with SingleTickerProviderStateMixin {
  static const _spin = Duration(milliseconds: 1100);

  late final AnimationController _animation;
  late final KdCastController _cast;

  @override
  void initState() {
    super.initState();
    _cast = ref.read(kdCastProvider.notifier);
    _animation = AnimationController(vsync: this, duration: _spin)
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

  void _toss() {
    if (_cast.toss() == null) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Giảm chuyển động: ghi hào ngay, không xoay.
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
              'TAM TIỀN · KHANG HY THÔNG BẢO',
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 11.5,
                color: HeritageColors.ritualGoldSoft,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 14),
            _Coins(animation: _animation, toss: s.lastToss, rolling: s.rolling),
            const SizedBox(height: 14),
            KdCastActions(
              state: s,
              tossLabel: (line) => 'Tung 3 đồng xu · Hào $line',
              rollingLabel: 'Đồng xu đang xoay…',
              onToss: _toss,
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

class _Coins extends StatelessWidget {
  const _Coins({
    required this.animation,
    required this.toss,
    required this.rolling,
  });

  final Animation<double> animation;
  final KdToss? toss;
  final bool rolling;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Mỗi cột rộng d + 16: ba cột luôn vừa chiều ngang có sẵn.
      final d = ((box.maxWidth - 48) / 3).clamp(40.0, 84.0);
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < 3; i++)
            SizedBox(
              width: d + 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Chừa chỗ cho đồng xu nảy lên khỏi khung.
                  SizedBox(
                    height: d,
                    child: OverflowBox(
                      maxWidth: d,
                      maxHeight: d * 2,
                      child: KdCoinFlip(
                        animation: animation,
                        index: i,
                        result: toss?.coins[i],
                        diameter: d,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  _Caption(
                    coin: rolling || toss == null ? null : toss!.coins[i],
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// Chữ dưới mỗi đồng xu: "Dương · 3đ" và tên mặt ("Mặt lưng" / "Càn Long");
/// "—" khi chưa có kết quả.
class _Caption extends StatelessWidget {
  const _Caption({required this.coin});

  final KdCoin? coin;

  @override
  Widget build(BuildContext context) {
    if (coin == null) {
      return Text(
        '—',
        style: HeritageText.sans(size: 12, color: HeritageColors.ritualText),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${coin!.label} · ${coin!.value}đ',
            maxLines: 1,
            style: HeritageText.sans(
              size: 12,
              weight: 700,
              color: HeritageColors.ritualTitle,
            ),
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            coin!.faceName,
            maxLines: 1,
            style: HeritageText.sans(
              size: 12,
              color: HeritageColors.ritualText,
            ),
          ),
        ),
      ],
    );
  }
}
