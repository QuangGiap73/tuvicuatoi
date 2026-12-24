import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/interpretation_models.dart';
import 'reader_palette.dart';

/// Hàng hành động cuối bài: Đổi góc diễn đạt · Hỏi AI mục này.
class ReaderActionsBar extends StatelessWidget {
  const ReaderActionsBar({
    required this.palette,
    required this.onRephrase,
    required this.onAskAi,
    super.key,
  });

  final ReaderPalette palette;
  final VoidCallback onRephrase;
  final VoidCallback onAskAi;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: palette.adviceFrame,
    fillWidth: true,
    shadow: false,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: _Action(
            icon: Icons.autorenew_rounded,
            label: 'Đổi góc diễn đạt',
            color: palette.muted,
            onTap: onRephrase,
          ),
        ),
        Expanded(
          child: _Action(
            icon: Icons.auto_awesome_rounded,
            label: 'Hỏi AI mục này →',
            color: palette.accent,
            bold: true,
            onTap: onAskAi,
          ),
        ),
      ],
    ),
  );
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.bold = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool bold;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 11.5,
                weight: bold ? 700 : 600,
                color: color,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Mục trước / Mục tiếp theo trong cùng nhóm.
class ReaderNeighborBar extends StatelessWidget {
  const ReaderNeighborBar({
    required this.palette,
    required this.previous,
    required this.next,
    required this.onSelect,
    super.key,
  });

  final ReaderPalette palette;
  final ReadingSection? previous;
  final ReadingSection? next;
  final ValueChanged<ReadingSection> onSelect;

  @override
  Widget build(BuildContext context) {
    if (previous == null && next == null) return const SizedBox.shrink();
    return Row(
      children: [
        Expanded(
          child: previous == null
              ? const SizedBox.shrink()
              : HeritageCapsButton(
                  label: 'Mục trước',
                  expand: true,
                  size: HeritageCapsSize.pill,
                  fontSize: 10.5,
                  leading: Icons.chevron_left_rounded,
                  tone: palette.toolTone,
                  onPressed: () => onSelect(previous!),
                ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: next == null
              ? const SizedBox.shrink()
              : HeritageCapsButton(
                  label: 'Mục tiếp theo',
                  expand: true,
                  size: HeritageCapsSize.pill,
                  fontSize: 10.5,
                  trailing: Icons.chevron_right_rounded,
                  tone: palette.toolTone,
                  onPressed: () => onSelect(next!),
                ),
        ),
      ],
    );
  }
}

/// Banner chéo sang trụ Tuệ Chỉ cuối bài (tính năng chưa ra mắt).
class ReaderPalmPromo extends StatelessWidget {
  const ReaderPalmPromo({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.plaque,
    fillWidth: true,
    padding: const EdgeInsets.fromLTRB(18, 14, 16, 14),
    onTap: onTap,
    child: Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFF1CC), Color(0xFFE5C377)],
            ),
          ),
          child: const Icon(
            Icons.back_hand_outlined,
            size: 19,
            color: HeritageColors.crimson,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Xem chỉ tay',
                style: HeritageText.sans(
                  size: 11,
                  weight: 600,
                  color: HeritageColors.onDarkGold,
                ),
              ),
              Text(
                'Khám phá các đường trên bàn tay',
                style: HeritageText.serif(
                  size: 13.5,
                  weight: 700,
                  color: HeritageColors.onCrimson,
                ),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.chevron_right_rounded,
          size: 22,
          color: HeritageColors.onDarkGold,
        ),
      ],
    ),
  );
}
