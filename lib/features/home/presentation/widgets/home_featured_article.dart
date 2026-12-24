import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/assets/heritage_art.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../controllers/home_providers.dart';
import 'home_journey.dart';

/// "Góc Cổ Thư & Cẩm Nang": bài nổi bật lấy từ API bài viết. Chưa có dữ liệu
/// (đang tải/lỗi mạng) thì cả mục ẩn đi, không để khung trống.
class HomeFeaturedArticle extends ConsumerWidget {
  const HomeFeaturedArticle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final article = ref.watch(homeFeaturedArticleProvider);
    if (article == null) return const SizedBox.shrink();
    final meta = [
      article.readTime,
      article.category,
    ].where((e) => e.trim().isNotEmpty).join(' · ');
    return RepaintBoundary(
      child: Column(
        children: [
          HomeSectionHeader(
            title: 'Góc Cổ Thư & Cẩm Nang',
            actionLabel: 'Thư viện',
            onAction: () => context.push(AppRoute.articles),
          ),
          const SizedBox(height: 8),
          HeritageFrame(
            onTap: () => context.push('${AppRoute.articles}/${article.slug}'),
            padding: const EdgeInsets.fromLTRB(26, 22, 24, 26),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: IgnorePointer(
                    child: Image(
                      image: AssetImage(HeritageArt.readingScene),
                      fit: BoxFit.cover,
                      alignment: Alignment.centerRight,
                      opacity: AlwaysStoppedAnimation(.16),
                      filterQuality: FilterQuality.low,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFFDF7), Color(0xFFF4E4BE)],
                        ),
                        border: Border.all(color: const Color(0xFFC89B49)),
                      ),
                      child: const Center(
                        child: HeritageIcon(
                          HeritageIcons.book,
                          size: 17,
                          color: HeritageColors.crimson,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            article.isFeatured
                                ? 'CỔ THƯ THUẬT SỐ · NỔI BẬT'
                                : 'CỔ THƯ THUẬT SỐ',
                            style: HeritageText.sans(
                              size: 9.5,
                              weight: 700,
                              color: HeritageColors.bronze,
                              letterSpacing: .5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            article.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: HeritageText.serif(size: 13, height: 1.3),
                          ),
                          if (meta.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              meta,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: HeritageText.sans(
                                size: 10,
                                weight: 400,
                                color: HeritageColors.inkMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const HeritageIcon(
                      HeritageIcons.chevronRight,
                      size: 14,
                      color: HeritageColors.bronze,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
