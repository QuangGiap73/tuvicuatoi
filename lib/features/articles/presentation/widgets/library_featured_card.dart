import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../domain/article_models.dart';
import 'library_article_row.dart';

/// Thẻ "Bài đọc nổi bật": bài `featured` do máy chủ chọn.
class LibraryFeaturedCard extends StatelessWidget {
  const LibraryFeaturedCard({
    required this.article,
    required this.onTap,
    super.key,
  });

  final Article article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: HeritageFrame(
      fillWidth: true,
      shadow: false,
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const _FeaturedBadge(),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  articleMeta(article),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: HeritageText.sans(
                    size: 10.5,
                    weight: 700,
                    color: HeritageColors.bronze,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            article.title,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: HeritageText.serif(
              size: 17,
              weight: 700,
              color: HeritageColors.crimson,
              height: 1.3,
            ),
          ),
          if (article.summary.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              article.summary,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: HeritageText.sans(
                size: 12,
                weight: 400,
                color: HeritageColors.inkMuted,
                height: 1.55,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Đọc cổ thư ngay',
                style: HeritageText.sans(
                  size: 12,
                  weight: 700,
                  color: HeritageColors.crimson,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: HeritageColors.crimson,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _FeaturedBadge extends StatelessWidget {
  const _FeaturedBadge();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: HeritageColors.crimson,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: Text(
        'BÀI ĐỌC NỔI BẬT',
        style: HeritageText.sans(
          size: 9.5,
          weight: 700,
          color: const Color(0xFFF8E1A6),
          letterSpacing: .6,
        ),
      ),
    ),
  );
}
