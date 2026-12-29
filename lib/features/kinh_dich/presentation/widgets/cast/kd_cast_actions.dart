import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../state/kd_cast_state.dart';

/// Phần dưới của các phòng gieo từng hào (đồng xu, cỏ thi): lời báo lỗi, nút
/// chính (tung / rút → Lập Lá Quẻ) và lối "Gieo nhanh 6 hào" / "Gieo lại".
class KdCastActions extends StatelessWidget {
  const KdCastActions({
    required this.state,
    required this.tossLabel,
    required this.rollingLabel,
    required this.onToss,
    required this.onSubmit,
    required this.onQuickFill,
    required this.onReset,
    super.key,
  });

  final KdCastState state;

  /// Nhãn nút khi còn hào cần gieo (vd. "Tung 3 đồng xu · Hào 1").
  final String Function(int line) tossLabel;

  /// Nhãn nút khi đồng xu / cỏ thi đang chuyển động.
  final String rollingLabel;
  final VoidCallback onToss;
  final VoidCallback onSubmit;
  final VoidCallback onQuickFill;
  final VoidCallback onReset;

  String get _label {
    final s = state;
    if (s.casting) return 'Đang lập quẻ…';
    if (s.rolling) return rollingLabel;
    if (s.isComplete) return s.error == null ? 'Lập Lá Quẻ' : 'Thử lập lại';
    return tossLabel(s.nextLine);
  }

  @override
  Widget build(BuildContext context) {
    final s = state;
    final busy = s.casting || s.rolling;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s.error != null) ...[
          Text(
            s.error!.message,
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 12.5,
              color: HeritageColors.ritualDanger,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
        ],
        HeritageCapsButton(
          label: _label,
          expand: true,
          leading: s.casting ? null : Icons.auto_awesome_outlined,
          onPressed: busy ? null : (s.isComplete ? onSubmit : onToss),
        ),
        const SizedBox(height: 4),
        KdTextLink(
          label: s.isComplete ? 'Gieo lại từ đầu' : 'Gieo nhanh 6 hào',
          onTap: busy ? null : (s.isComplete ? onReset : onQuickFill),
        ),
      ],
    );
  }
}

/// Chữ gạch chân bấm được trên nền tối.
class KdTextLink extends StatelessWidget {
  const KdTextLink({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          child: Text(
            label,
            style: HeritageText.sans(
              size: 13,
              weight: 500,
              color: onTap == null
                  ? HeritageColors.ritualText.withValues(alpha: .5)
                  : HeritageColors.ritualGoldSoft,
            ).copyWith(decoration: TextDecoration.underline),
          ),
        ),
      ),
    ),
  );
}
