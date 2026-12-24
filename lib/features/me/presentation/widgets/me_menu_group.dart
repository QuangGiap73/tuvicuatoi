import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../domain/me_menu.dart';
import '../me_actions.dart';

/// Một nhóm menu: thẻ giấy sáng hoặc thẻ gỗ gụ, tiêu đề chữ hoa, các dòng
/// cách nhau bằng đường kẻ mảnh. Không theo dõi provider nào (chỉ giữ `ref` để
/// mở màn), nên dựng đúng một lần; các dòng là widget thường, không phải
/// ConsumerWidget.
class MeMenuGroupCard extends ConsumerWidget {
  const MeMenuGroupCard({required this.group, super.key});

  final MeMenuGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = group.dark;
    final line = dark ? const Color(0x29F0CF82) : const Color(0x38C9A35B);
    final children = <Widget>[
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          group.title.toUpperCase(),
          style: HeritageText.sans(
            size: 10,
            weight: 700,
            color: dark ? const Color(0xFFF0CF82) : HeritageColors.bronze,
            letterSpacing: 1.3,
          ),
        ),
      ),
      Divider(height: 1, thickness: 1, color: line),
      for (var i = 0; i < group.items.length; i++) ...[
        if (i > 0)
          Divider(height: 1, thickness: 1, color: line.withAlpha(0x1F)),
        _MenuRow(
          item: group.items[i],
          dark: dark,
          onTap: () => MeActions.open(context, ref, group.items[i].destination),
        ),
      ],
    ];
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
    return RepaintBoundary(
      child: dark
          ? HeritageDarkPanel(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: body,
            )
          : HeritageFrame(
              fillWidth: true,
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: body,
            ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.item, required this.dark, required this.onTap});

  final MeMenuItem item;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconColor = dark ? const Color(0xFFE9C878) : HeritageColors.crimson;
    return Semantics(
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          splashColor: HeritageColors.gold.withValues(alpha: .18),
          highlightColor: HeritageColors.gold.withValues(alpha: .08),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Row(
              children: [
                SizedBox(
                  width: 32,
                  child: Icon(item.icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HeritageText.sans(
                      size: 12,
                      weight: 600,
                      color: dark
                          ? const Color(0xFFFFF8E8)
                          : HeritageColors.ink,
                    ),
                  ),
                ),
                if (item.tag != null) ...[
                  _Tag(label: item.tag!),
                  const SizedBox(width: 6),
                ],
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: dark
                      ? const Color(0xB3F0CF82)
                      : HeritageColors.inkMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xFFE2F3EA),
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: const Color(0xFF4E9E7D)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      child: Text(
        label,
        style: HeritageText.sans(
          size: 9,
          weight: 700,
          color: const Color(0xFF1B5E43),
        ),
      ),
    ),
  );
}
