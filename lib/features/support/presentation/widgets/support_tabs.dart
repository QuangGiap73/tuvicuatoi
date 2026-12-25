import 'package:flutter/material.dart';

import '../../../../core/widgets/heritage/heritage_caps_button.dart';

enum SupportTab { chat, faq }

/// Hai tab "Chat CSKH" / "Câu Hỏi FAQ": tab đang chọn đỏ son, tab kia vàng.
class SupportTabs extends StatelessWidget {
  const SupportTabs({
    required this.current,
    required this.onChanged,
    super.key,
  });

  final SupportTab current;
  final ValueChanged<SupportTab> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
    child: Row(
      children: [
        Expanded(
          child: _pill(
            SupportTab.chat,
            'Chat CSKH',
            Icons.chat_bubble_outline_rounded,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _pill(
            SupportTab.faq,
            'Câu Hỏi FAQ',
            Icons.help_outline_rounded,
          ),
        ),
      ],
    ),
  );

  Widget _pill(SupportTab tab, String label, IconData icon) => Semantics(
    selected: current == tab,
    child: HeritageCapsButton(
      label: label,
      leading: icon,
      expand: true,
      size: HeritageCapsSize.pill,
      fontSize: 11.5,
      tone: current == tab ? HeritageTone.crimson : HeritageTone.gold,
      onPressed: () => onChanged(tab),
    ),
  );
}
