import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_controls.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';

/// Một dòng cài đặt: icon, tiêu đề, mô tả và [trailing] bên phải.
/// [comingSoon] làm mờ dòng và gắn nhãn "Sắp có"; chạm vào chỉ báo sắp ra mắt.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.comingSoon = false,
    this.last = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final bool comingSoon;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: HeritageColors.crimson),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: HeritageText.sans(
                          size: 12.5,
                          weight: 700,
                          color: const Color(0xFF2A1D17),
                          height: 1.25,
                        ),
                      ),
                    ),
                    if (comingSoon) ...[
                      const SizedBox(width: 6),
                      const _SoonTag(),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: HeritageText.sans(
                    size: 10.5,
                    weight: 400,
                    color: HeritageColors.inkMuted,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          trailing,
        ],
      ),
    );
    final content = comingSoon
        ? GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showComingSoon(context, title),
            child: Opacity(opacity: .55, child: IgnorePointer(child: row)),
          )
        : row;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: Color(0x4DB48D48))),
      ),
      child: content,
    );
  }
}

class _SoonTag extends StatelessWidget {
  const _SoonTag();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0x26C9A35B),
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: HeritageColors.gold),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      child: Text(
        'Sắp có',
        style: HeritageText.sans(
          size: 8.5,
          weight: 700,
          color: HeritageColors.bronze,
        ),
      ),
    ),
  );
}

/// Công tắc giả cho dòng chưa có tính năng (luôn ở trạng thái tắt).
class SettingsOffSwitch extends StatelessWidget {
  const SettingsOffSwitch({required this.label, super.key});
  final String label;

  @override
  Widget build(BuildContext context) =>
      HeritageSwitch(value: false, label: label, onChanged: (_) {});
}

/// Nút tròn nhỏ "A-" / "A+" của dòng cỡ chữ.
class SettingsRoundButton extends StatelessWidget {
  const SettingsRoundButton({
    required this.label,
    required this.filled,
    this.onTap,
    super.key,
  });
  final String label;
  final bool filled;

  /// `null`: nút bị khoá (làm mờ, không bấm được).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label == 'A-' ? 'Giảm cỡ chữ' : 'Tăng cỡ chữ',
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Opacity(opacity: onTap == null ? .4 : 1, child: _disc()),
    ),
  );

  Widget _disc() => Container(
    width: 32,
    height: 32,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        center: const Alignment(-.3, -.4),
        radius: 1,
        colors: filled
            ? const [Color(0xFF9A261C), Color(0xFF5B120C)]
            : const [Color(0xFFFFFDF7), Color(0xFFF3E1B6)],
      ),
      border: Border.all(
        color: filled ? const Color(0xFFD9B45A) : const Color(0xFFC99E4E),
        width: 1.25,
      ),
    ),
    child: Text(
      label,
      style: HeritageText.sans(
        size: 11,
        weight: 700,
        color: filled ? const Color(0xFFFFF5DC) : HeritageColors.crimson,
      ),
    ),
  );
}
