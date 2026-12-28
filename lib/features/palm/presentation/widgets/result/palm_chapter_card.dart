import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/palm_enums.dart';
import '../../../domain/palm_reading.dart';
import '../../providers/palm_result_ui_provider.dart';

/// Thẻ một hồi luận giải của chủ đề đang chọn: tiêu đề, nội dung, nút chọn hồi.
/// Hồi chưa mở chỉ hiện tiêu đề và đoạn dẫn, kèm lời mời mở khóa.
class PalmChapterCard extends ConsumerWidget {
  const PalmChapterCard({
    required this.theme,
    required this.unlockedFull,
    required this.onDelete,
    required this.onUnlock,
    super.key,
  });

  final PalmTheme theme;
  final bool unlockedFull;
  final VoidCallback onDelete;

  /// Mở bảng mở khóa trọn bộ 16 hồi.
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(
      palmResultUiProvider.select((s) => s.chapterOf(theme.code)),
    );
    final open = theme.chapters;
    final total = theme.totalChapters;
    final current = total == 0 ? 0 : index.clamp(0, total - 1);
    final isOpen = current < open.length;
    final chapter = isOpen ? open[current] : null;
    final locked = isOpen ? null : theme.lockedChapters[current - open.length];
    final number = chapter?.number ?? locked?.number ?? current + 1;
    return HeritageFrame(
      style: HeritageFrameStyle.card,
      fillWidth: true,
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(
            position: 'HỒI $number / $total',
            theme: theme.title.toUpperCase(),
            unlocked: isOpen,
          ),
          const SizedBox(height: 10),
          if (chapter != null)
            _OpenBody(chapter: chapter)
          else if (locked != null)
            _LockedBody(theme: theme, locked: locked, onUnlock: onUnlock)
          else
            _SummaryOnly(theme: theme),
          if (total > 1) ...[
            const SizedBox(height: 16),
            _ChapterPills(
              code: theme.code,
              open: open,
              locked: theme.lockedChapters,
              selected: current,
            ),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0x33C9A35B)),
          _Footer(
            unlockedFull: unlockedFull,
            onDelete: onDelete,
            onUnlock: onUnlock,
          ),
        ],
      ),
    );
  }
}

/// Dòng đầu thẻ: "HỒI 1 / 4" luôn đọc được (cố định), tên chủ đề dài thì cắt
/// bớt, và trạng thái mở khóa bằng biểu tượng + chữ ngắn.
class _Header extends StatelessWidget {
  const _Header({
    required this.position,
    required this.theme,
    required this.unlocked,
  });

  final String position;
  final String theme;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final eyebrow = HeritageText.sans(
      size: 10,
      weight: 700,
      color: HeritageColors.bronze,
      letterSpacing: 1,
    );
    final status = unlocked ? const Color(0xFF2E7D4F) : HeritageColors.crimson;
    return Row(
      children: [
        const Icon(Icons.spa_outlined, size: 14, color: HeritageColors.bronze),
        const SizedBox(width: 6),
        // Một dòng chữ co giãn: "HỒI 1 / 4" đứng đầu nên chỉ phần tên chủ đề
        // phía sau bị cắt khi hết chỗ, không bao giờ làm tràn hàng.
        Expanded(
          child: Text.rich(
            TextSpan(
              text: position,
              children: [
                TextSpan(
                  text: ' · $theme',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: eyebrow,
          ),
        ),
        const SizedBox(width: 8),
        Icon(
          unlocked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
          size: 12,
          color: status,
        ),
        const SizedBox(width: 3),
        Text(
          unlocked ? 'Đã mở khóa' : 'Đang khóa',
          style: HeritageText.sans(size: 10, weight: 700, color: status),
        ),
      ],
    );
  }
}

class _OpenBody extends StatelessWidget {
  const _OpenBody({required this.chapter});

  final PalmChapter chapter;

  @override
  Widget build(BuildContext context) {
    // Tách đoạn để mỗi đoạn là một Text riêng: không phải đo một khối chữ khổng lồ.
    final paragraphs = chapter.body
        .split(RegExp(r'\n\s*\n'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (chapter.title.isNotEmpty)
          Text(
            chapter.title,
            style: HeritageText.serif(
              size: 15.5,
              color: HeritageColors.crimson,
              height: 1.35,
            ),
          ),
        for (final paragraph in paragraphs)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              paragraph,
              style: HeritageText.reading(
                size: 15.5,
                color: HeritageColors.ink,
              ),
            ),
          ),
      ],
    );
  }
}

class _LockedBody extends StatelessWidget {
  const _LockedBody({
    required this.theme,
    required this.locked,
    required this.onUnlock,
  });

  final VoidCallback onUnlock;

  final PalmTheme theme;
  final PalmLockedChapter locked;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        locked.title,
        style: HeritageText.serif(
          size: 15.5,
          color: HeritageColors.crimson,
          height: 1.35,
        ),
      ),
      if (theme.teaser.isNotEmpty) ...[
        const SizedBox(height: 12),
        // Đoạn dẫn mờ dần: gợi nội dung phía sau mà không lộ phần bị khóa.
        ShaderMask(
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black, Colors.transparent],
          ).createShader(rect),
          blendMode: BlendMode.dstIn,
          child: Text(
            theme.teaser,
            maxLines: 4,
            overflow: TextOverflow.clip,
            style: HeritageText.reading(size: 15.5, color: HeritageColors.ink),
          ),
        ),
      ],
      const SizedBox(height: 14),
      Center(
        child: HeritageCapsButton(
          label: 'Mở khóa hồi này',
          leading: Icons.lock_open_rounded,
          size: HeritageCapsSize.pill,
          fontSize: 11.5,
          onPressed: onUnlock,
        ),
      ),
    ],
  );
}

/// Chủ đề không có hồi nào (máy chủ chỉ gửi tóm tắt).
class _SummaryOnly extends StatelessWidget {
  const _SummaryOnly({required this.theme});

  final PalmTheme theme;

  @override
  Widget build(BuildContext context) => Text(
    theme.summary.isEmpty ? 'Chưa có nội dung cho chủ đề này.' : theme.summary,
    style: HeritageText.reading(size: 15.5, color: HeritageColors.ink),
  );
}

class _ChapterPills extends ConsumerWidget {
  const _ChapterPills({
    required this.code,
    required this.open,
    required this.locked,
    required this.selected,
  });

  final PalmThemeCode code;
  final List<PalmChapter> open;
  final List<PalmLockedChapter> locked;
  final int selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.read(palmResultUiProvider.notifier);
    final numbers = [
      for (final c in open) (c.number, false),
      for (final c in locked) (c.number, true),
    ];
    // Lưới đều: các nút cùng bề rộng, số cột chia cho số hàng cân nhau (4 hồi
    // thành 4 cột hoặc 2×2, không bao giờ 3 + 1 lệch).
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 8.0;
        const minWidth = 76.0;
        final count = numbers.length;
        final fit = ((box.maxWidth + gap) ~/ (minWidth + gap)).clamp(1, count);
        final rows = (count / fit).ceil();
        final columns = (count / rows).ceil();
        final width = (box.maxWidth - gap * (columns - 1)) / columns;
        return Column(
          children: [
            for (var r = 0; r < rows; r++) ...[
              if (r > 0) const SizedBox(height: gap),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var c = 0; c < columns; c++)
                    if (r * columns + c < count) ...[
                      if (c > 0) const SizedBox(width: gap),
                      SizedBox(
                        width: width,
                        child: _pill(ui, numbers, r * columns + c),
                      ),
                    ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _pill(PalmResultUi ui, List<(int, bool)> numbers, int i) =>
      HeritageCapsButton(
        label: 'Hồi ${numbers[i].$1}',
        size: HeritageCapsSize.pill,
        fontSize: 11,
        expand: true,
        horizontalPadding: 8,
        leading: numbers[i].$2 ? Icons.lock_outline_rounded : null,
        tone: i == selected ? HeritageTone.crimson : HeritageTone.gold,
        onPressed: () => ui.selectChapter(code, i),
      );
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.unlockedFull,
    required this.onDelete,
    required this.onUnlock,
  });

  final VoidCallback onUnlock;

  final bool unlockedFull;
  final VoidCallback onDelete;

  @override
  // Wrap: chữ đã phóng theo cỡ thật nên hai nút có thể xuống dòng ở màn hẹp.
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: unlockedFull ? WrapAlignment.end : WrapAlignment.spaceBetween,
      children: [
        if (!unlockedFull)
          _TextAction(
            icon: Icons.lock_open_rounded,
            label: 'Mở đủ 16 hồi',
            onTap: onUnlock,
          ),
        _TextAction(
          icon: Icons.delete_outline_rounded,
          label: 'Xóa ảnh NĐ13',
          onTap: onDelete,
        ),
      ],
    ),
  );
}

class _TextAction extends StatelessWidget {
  const _TextAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: HeritageColors.crimson),
          const SizedBox(width: 5),
          Text(
            label,
            style: HeritageText.sans(
              size: 11,
              weight: 600,
              color: HeritageColors.crimson,
            ),
          ),
        ],
      ),
    ),
  );
}
