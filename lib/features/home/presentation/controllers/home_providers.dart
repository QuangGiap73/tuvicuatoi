import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../articles/domain/article_models.dart';
import '../../../articles/presentation/providers/article_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../daily_fortune/domain/daily_fortune.dart';
import '../../../notifications/data/notification_repository.dart';
import '../../domain/home_greeting.dart';
import '../../domain/home_hero_content.dart';
import 'home_clock.dart';
import 'home_today_controller.dart';

/// Số Xu; `null` khi là khách.
final homeCoinBalanceProvider = Provider<int?>(
  (ref) => ref.watch(
    authControllerProvider.select((s) => s.asData?.value?.user.coinBalance),
  ),
);

/// Dữ liệu dòng chào; chỉ phát khi tên/năm sinh/canh giờ/trạng thái đăng nhập đổi.
final homeGreetingProvider = Provider<HomeGreeting>((ref) {
  final user = ref.watch(
    authControllerProvider.select(
      (s) => s.asData?.value?.user == null
          ? null
          : (
              name: s.asData!.value!.user.fullName,
              birth: s.asData!.value!.user.birthDate,
            ),
    ),
  );
  return HomeGreeting.from(
    fullName: user?.name,
    birthDate: user?.birth,
    branch: ref.watch(homeHourBranchProvider),
    isGuest: user == null,
  );
});

final homeAvatarUrlProvider = Provider<String?>(
  (ref) => ref.watch(
    authControllerProvider.select((s) => s.asData?.value?.user.avatarUrl),
  ),
);

final homeHasUnreadProvider = Provider<bool>(
  (ref) => ref.watch(
    unreadNotificationCountProvider.select((c) => (c.asData?.value ?? 0) > 0),
  ),
);

/// Dòng phụ của thẻ Hero, ghép từ nhịp đang xem, canh giờ và lịch hôm nay.
final homeHeroSubtitleProvider = Provider<String>((ref) {
  return HomeHeroContent.subtitle(
    rhythm: ref.watch(homeRhythmProvider),
    branch: ref.watch(homeHourBranchProvider),
    canChiDay: ref.watch(homeCanChiDayProvider),
    auspicious: ref.watch(homeAuspiciousBranchesProvider),
  );
});

/// Bài viết nổi bật; `null` khi chưa tải được.
final homeFeaturedArticleProvider = Provider<Article?>(
  (ref) => ref.watch(
    articleCatalogControllerProvider.select((s) {
      final catalog = s.catalog;
      if (catalog == null) return null;
      return catalog.featured ??
          (catalog.articles.isEmpty ? null : catalog.articles.first);
    }),
  ),
);

/// Số lá số đã lưu của người dùng; `null` khi khách hoặc chưa biết.
final homeSavedChartsProvider = Provider<int?>(
  (ref) => ref.watch(
    authControllerProvider.select(
      (s) => s.asData?.value?.user.savedChartsCount,
    ),
  ),
);

/// Làm mới mọi nguồn dữ liệu của Trang chủ song song.
Future<void> refreshHome(WidgetRef ref) async {
  ref.invalidate(homeTodayProvider);
  ref.invalidate(unreadNotificationCountProvider);
  await Future.wait<Object?>([
    ref
        .read(authControllerProvider.notifier)
        .refreshProfile()
        .catchError((_) {}),
    ref.read(articleCatalogControllerProvider.notifier).load(force: true),
    ref
        .read(homeTodayProvider.future)
        .then<Object?>((DailyFortune f) => f)
        .catchError((_) => null),
  ]);
}
