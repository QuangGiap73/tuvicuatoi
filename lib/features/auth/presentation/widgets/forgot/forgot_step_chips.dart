import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../state/forgot_password_state.dart';

/// Ba nhãn bước "1. Email · 2. Mã OTP · 3. MK Mới". Bước hiện tại đỏ son; chỉ
/// chạm được các bước đã qua để quay lại sửa, không nhảy tới bước chưa có mã.
class ForgotStepChips extends StatelessWidget {
  const ForgotStepChips({required this.step, required this.onBack, super.key});

  final ForgotPasswordStep step;
  final ValueChanged<ForgotPasswordStep> onBack;

  static const _labels = ['1. Email', '2. Mã OTP', '3. MK Mới'];

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final target in ForgotPasswordStep.values) ...[
        if (target.index > 0) const SizedBox(width: 6),
        Expanded(
          child: _Chip(
            label: _labels[target.index],
            active: target == step,
            onTap: target.index < step.index ? () => onBack(target) : null,
          ),
        ),
      ],
    ],
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    selected: active,
    label: label,
    excludeSemantics: true,
    child: SizedBox(
      height: 32,
      child: HeritageFrame(
        style: active
            ? HeritageFrameStyle.tileCrimson
            : HeritageFrameStyle.tile,
        shadow: false,
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: HeritageText.sans(
              size: 11,
              weight: 700,
              color: active
                  ? HeritageColors.goldHighlight
                  : HeritageColors.inkLabel,
            ),
          ),
        ),
      ),
    ),
  );
}
