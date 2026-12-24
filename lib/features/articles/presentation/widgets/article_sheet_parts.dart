import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/settings/app_settings_controller.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_background.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../domain/article_blocks.dart';
import '../../domain/article_models.dart';
import '../providers/article_providers.dart';
import 'article_paper_strip.dart';

const _bodyInk = Color(0xFF241914);

/// Đầu bài: chuyên mục · thời gian đọc, ngày đăng, tiêu đề, tác giả, tóm tắt.
class ArticleSheetHead extends ConsumerWidget {
  const ArticleSheetHead({required this.article, super.key});

  final Article article;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paper = ref.watch(articlePaperProvider);
    final eyebrow = [
      article.category,
      article.readTime,
    ].where((part) => part.trim().isNotEmpty).join(' · ').toUpperCase();
    return ArticlePaperStrip(
      paper: paper,
      part: PaperPart.head,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    eyebrow,
                    style: HeritageText.sans(
                      size: 10.5,
                      weight: 700,
                      color: HeritageColors.bronze,
                      letterSpacing: .5,
                      height: 1.4,
                    ),
                  ),
                ),
                if (article.publishDate.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  Text(
                    article.publishDate,
                    style: HeritageText.sans(
                      size: 10.5,
                      weight: 400,
                      color: HeritageColors.inkMuted,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Text(
              article.title,
              style: HeritageText.serif(
                size: 19,
                weight: 700,
                color: HeritageColors.crimson,
                height: 1.3,
              ),
            ),
            if (article.author.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Tác giả: ${article.author}',
                style: HeritageText.sans(
                  size: 10.5,
                  weight: 400,
                  color: HeritageColors.inkMuted,
                ),
              ),
            ],
            const SizedBox(height: 14),
            const SizedBox(
              width: double.infinity,
              child: HeritageLotusDivider(),
            ),
            if (article.summary.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                article.summary,
                style: HeritageText.sans(
                  size: 12.5,
                  weight: 500,
                  color: HeritageColors.inkMuted,
                  height: 1.6,
                ).copyWith(fontStyle: FontStyle.italic),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Một khối của thân bài. Cỡ chữ theo cài đặt đọc chung (`readerPrefs`), nên
/// đổi cỡ chữ ở màn luận giải cũng áp dụng ở đây.
class ArticleBlockTile extends ConsumerWidget {
  const ArticleBlockTile({required this.block, super.key});

  final ArticleBlock block;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paper = ref.watch(articlePaperProvider);
    final size = ref
        .watch(readerPrefsProvider.select((prefs) => prefs.fontSize))
        .toDouble();
    return ArticlePaperStrip(
      paper: paper,
      part: PaperPart.middle,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          block.isHeading ? 12 : 0,
          22,
          block.isHeading ? 8 : 14,
        ),
        child: _content(size),
      ),
    );
  }

  Widget _content(double size) {
    switch (block.kind) {
      case ArticleBlockKind.h1:
      case ArticleBlockKind.h2:
      case ArticleBlockKind.h3:
        final style = HeritageText.serif(
          size: switch (block.kind) {
            ArticleBlockKind.h1 => 18,
            ArticleBlockKind.h2 => 15.5,
            _ => 14,
          },
          weight: 700,
          color: block.kind == ArticleBlockKind.h3
              ? HeritageColors.ink
              : HeritageColors.crimson,
          height: 1.35,
        );
        return Text(block.plainText, style: style);
      case ArticleBlockKind.paragraph:
        return _rich(size);
      case ArticleBlockKind.bullet:
        return _listItem('•', size);
      case ArticleBlockKind.numbered:
        return _listItem(block.marker ?? '•', size);
    }
  }

  Widget _listItem(String marker, double size) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: marker.length > 2 ? 30 : 22,
        child: Text(
          marker,
          style: HeritageText.reading(
            size: size,
            color: HeritageColors.crimson,
            weight: 700,
          ),
        ),
      ),
      Expanded(child: _rich(size)),
    ],
  );

  Widget _rich(double size) {
    final base = HeritageText.reading(size: size, color: _bodyInk);
    return Text.rich(
      TextSpan(
        children: [
          for (final run in block.runs)
            TextSpan(
              text: run.text,
              style: TextStyle(
                fontWeight: run.bold ? FontWeight.w700 : null,
                fontStyle: run.italic ? FontStyle.italic : null,
              ),
            ),
        ],
      ),
      style: base,
    );
  }
}

/// Cuối bài: nhãn (nếu khác chuyên mục) và nút chia sẻ.
class ArticleSheetFoot extends ConsumerWidget {
  const ArticleSheetFoot({
    required this.article,
    required this.onShare,
    super.key,
  });

  final Article article;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paper = ref.watch(articlePaperProvider);
    final tags = article.tags
        .where((tag) => tag != article.category)
        .toList(growable: false);
    return ArticlePaperStrip(
      paper: paper,
      part: PaperPart.foot,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (tags.isNotEmpty) ...[
              Wrap(
                spacing: 7,
                runSpacing: 6,
                children: [for (final tag in tags) _TagChip(tag)],
              ),
              const SizedBox(height: 16),
            ],
            HeritageCapsButton(
              label: 'Chia Sẻ Bài',
              tone: HeritageTone.gold,
              size: HeritageCapsSize.pill,
              leading: Icons.ios_share_rounded,
              onPressed: onShare,
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xFFFAF1DC),
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: const Color(0x99C9A35B)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      child: Text(
        label,
        style: HeritageText.sans(
          size: 10,
          weight: 600,
          color: const Color(0xFF6E1A13),
        ),
      ),
    ),
  );
}
