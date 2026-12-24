import 'package:flutter/material.dart';

import '../../../../core/text/vietnamese_fold.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_seal.dart';
import '../../domain/article_models.dart';

/// "5 phút đọc · Vận Hạn Năm": thời gian đọc và chuyên mục lấy từ máy chủ.
String articleMeta(Article article) => [
  article.readTime,
  article.category,
].where((part) => part.trim().isNotEmpty).join(' · ');

/// Ấn của chuyên mục. Chuyên mục lạ (máy chủ thêm mới) dùng ấn quyển sách.
String articleSealIcon(String category) {
  final key = foldVietnamese(category);
  if (key.contains('phong thuy')) return HeritageIcons.pillarPhongThuy;
  if (key.contains('van han') || key.contains('luan giai')) {
    return HeritageIcons.pillarTuvi;
  }
  if (key.contains('chi tay') || key.contains('nhan tuong')) {
    return HeritageIcons.pillarPalm;
  }
  if (key.contains('kinh dich')) return HeritageIcons.pillarKinhDich;
  return HeritageIcons.book;
}

/// Hàng bài trong "Cẩm nang tuyển chọn" và "Bài viết liên quan".
class LibraryArticleRow extends StatelessWidget {
  const LibraryArticleRow({
    required this.article,
    required this.onTap,
    super.key,
  });

  final Article article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Semantics(
      button: true,
      label: '${article.title}, ${articleMeta(article)}',
      excludeSemantics: true,
      child: HeritageFrame(
        style: HeritageFrameStyle.cardCompact,
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(22, 16, 16, 16),
        onTap: onTap,
        child: Row(
          children: [
            HeritageSeal(
              icon: articleSealIcon(article.category),
              size: 44,
              iconSize: 22,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    article.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: HeritageText.serif(
                      size: 13.5,
                      weight: 700,
                      color: HeritageColors.ink,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    articleMeta(article),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HeritageText.sans(
                      size: 10.5,
                      weight: 400,
                      color: HeritageColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: HeritageColors.bronze,
            ),
          ],
        ),
      ),
    ),
  );
}
