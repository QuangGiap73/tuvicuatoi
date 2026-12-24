import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/interpretation_models.dart';
import '../../providers/reading_catalog_providers.dart';

const _openGreen = Color(0xFF1E5631);

/// Thẻ một mục luận giải. Mỗi thẻ chỉ theo dõi trạng thái và dòng chính tinh
/// của chính nó, nên mở khóa một mục chỉ dựng lại đúng thẻ đó.
class ReadingSectionCard extends ConsumerWidget {
  const ReadingSectionCard({
    required this.section,
    required this.onOpen,
    super.key,
  });

  final ReadingSection section;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(readingCardStatusProvider(section));
    final starLine = ref.watch(
      readingPalaceLinesProvider.select((lines) => lines[section.sectionSlug]),
    );
    final view = _CardView.of(status, section);
    return RepaintBoundary(
      child: Semantics(
        button: true,
        label: '${section.title}, ${view.semantics}',
        excludeSemantics: true,
        child: HeritageFrame(
          style: HeritageFrameStyle.cardCompact,
          fillWidth: true,
          padding: const EdgeInsets.fromLTRB(20, 18, 16, 16),
          onTap: onOpen,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      section.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.serif(
                        size: 12.5,
                        weight: 700,
                        height: 1.25,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(view.lockIcon, size: 15, color: view.lockColor),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _description(starLine),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: HeritageText.sans(
                  size: 10.5,
                  weight: 400,
                  color: HeritageColors.inkMuted,
                  height: 1.4,
                ),
              ),
              const Spacer(),
              const SizedBox(height: 8),
              const Divider(height: 1, color: Color(0x66C9A35B)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      view.action,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.sans(
                        size: 10,
                        weight: 700,
                        color: view.actionColor,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: HeritageColors.bronze,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _description(String? starLine) {
    if (starLine != null && starLine.isNotEmpty) return starLine;
    if (section.subtitle.trim().isNotEmpty) return section.subtitle.trim();
    if (section.summary.trim().isNotEmpty) return section.summary.trim();
    return 'Nội dung luận giải chuyên sâu cho lá số này.';
  }
}

/// Cách trình bày của một thẻ theo trạng thái mở khóa.
class _CardView {
  const _CardView({
    required this.lockIcon,
    required this.lockColor,
    required this.action,
    required this.actionColor,
    required this.semantics,
  });

  final IconData lockIcon;
  final Color lockColor;
  final String action;
  final Color actionColor;
  final String semantics;

  static _CardView of(UnlockStatus status, ReadingSection section) =>
      switch (status) {
        UnlockStatus.unlocked => const _CardView(
          lockIcon: Icons.lock_open_rounded,
          lockColor: _openGreen,
          action: 'Đọc ngay',
          actionColor: _openGreen,
          semantics: 'đã mở, chạm để đọc',
        ),
        UnlockStatus.syncing => const _CardView(
          lockIcon: Icons.lock_open_rounded,
          lockColor: HeritageColors.bronze,
          action: 'Đang đồng bộ…',
          actionColor: HeritageColors.bronze,
          semantics: 'đã thanh toán, đang đồng bộ',
        ),
        UnlockStatus.confirming || UnlockStatus.submitting => const _CardView(
          lockIcon: Icons.lock_clock_rounded,
          lockColor: HeritageColors.bronze,
          action: 'Đang xử lý…',
          actionColor: HeritageColors.bronze,
          semantics: 'đang xử lý mở khóa',
        ),
        UnlockStatus.idle || UnlockStatus.failed => _CardView(
          lockIcon: Icons.lock_outline_rounded,
          lockColor: HeritageColors.bronze,
          action: '${section.coinCost} Xu',
          actionColor: HeritageColors.crimson,
          semantics: 'đang khóa, ${section.coinCost} Xu',
        ),
      };
}
