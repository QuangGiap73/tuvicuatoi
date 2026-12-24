import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/heritage_tokens.dart';
import '../../../core/widgets/heritage/falling_petals.dart';
import '../../../core/widgets/heritage/heritage_background.dart';
import '../../articles/presentation/providers/article_providers.dart';
import 'controllers/home_clock.dart';
import 'controllers/home_providers.dart';
import 'widgets/home_featured_article.dart';
import 'widgets/home_header.dart';
import 'widgets/home_hero_card.dart';
import 'widgets/home_journey.dart';
import 'widgets/home_pillars.dart';

/// Trang chủ (TAB-01): header, thẻ Hero theo nhịp ngày, 5 trụ cột, hành trình
/// và bài nổi bật. Mỗi mục là một widget độc lập đọc đúng provider của nó.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Timer có thể bị hoãn khi app ở nền: về lại foreground thì căn giờ lại.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(homeClockProvider.notifier).sync(),
    );
    Future.microtask(() {
      if (mounted) ref.read(articleCatalogControllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: HeritageBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Material(
              type: MaterialType.transparency,
              child: RefreshIndicator(
                color: HeritageColors.crimson,
                backgroundColor: HeritageColors.silkIvory,
                onRefresh: () => refreshHome(ref),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        14,
                        media.padding.top + 14,
                        14,
                        media.padding.bottom + 20,
                      ),
                      sliver: SliverList.list(
                        children: const [
                          HomeHeader(),
                          SizedBox(height: 14),
                          HomeHeroCard(),
                          SizedBox(height: 18),
                          Center(
                            child: HeritageSectionTitle('5 TRỤ CỘT DI SẢN'),
                          ),
                          SizedBox(height: 14),
                          HomePillars(),
                          SizedBox(height: 18),
                          HomeJourney(),
                          SizedBox(height: 18),
                          HomeFeaturedArticle(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Cánh hoa nằm trên nội dung nhưng không nhận chạm; Ticker tự dừng
            // khi tab Trang chủ bị ẩn.
            const FallingPetals(count: 9),
          ],
        ),
      ),
    );
  }
}
