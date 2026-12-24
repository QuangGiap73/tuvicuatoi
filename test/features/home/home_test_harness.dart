import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:tuvicuatoi/features/articles/data/article_repository.dart';
import 'package:tuvicuatoi/features/articles/domain/article_models.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/daily_fortune/data/daily_fortune_repository.dart';
import 'package:tuvicuatoi/features/daily_fortune/domain/daily_calendar.dart';
import 'package:tuvicuatoi/features/daily_fortune/domain/daily_fortune.dart';
import 'package:tuvicuatoi/features/daily_fortune/domain/fortune_hour.dart';
import 'package:tuvicuatoi/features/home/presentation/home_page.dart';
import 'package:tuvicuatoi/features/notifications/data/notification_repository.dart';

class FakeAuth extends AuthController {
  FakeAuth(this.session);
  final AuthSession? session;

  @override
  Future<AuthSession?> build() async => session;

  @override
  Future<void> refreshProfile() async {}
}

class FakeFortuneRepository implements DailyFortuneRepository {
  FakeFortuneRepository({this.fail = false});
  final bool fail;
  int calls = 0;

  @override
  Future<DailyFortune> getCalendar({
    required DateTime date,
    CancelToken? cancelToken,
  }) async {
    calls++;
    if (fail) throw DioException(requestOptions: RequestOptions());
    return DailyFortune(
      date: date,
      calendar: DailyCalendar(
        solarDate: date,
        dayOfWeek: 'Thứ Ba',
        lunarDay: 12,
        lunarMonth: 11,
        lunarYear: 2026,
        isLeapMonth: false,
        canChiDay: 'Giáp Tý',
        canChiMonth: 'Canh Tý',
        canChiYear: 'Bính Ngọ',
        canChiHour: 'Giáp Tý',
        dayNayin: 'Hải Trung Kim',
        dayElement: 'Kim',
        solarTerm: 'Đông chí',
        hours: const [
          FortuneHour(
            branch: 'Tý',
            time: '23:00 - 00:59',
            isAuspicious: true,
            starName: 'Thanh Long',
          ),
          FortuneHour(
            branch: 'Tỵ',
            time: '09:00 - 10:59',
            isAuspicious: true,
            starName: 'Kim Quỹ',
          ),
          FortuneHour(
            branch: 'Mùi',
            time: '13:00 - 14:59',
            isAuspicious: true,
            starName: 'Ngọc Đường',
          ),
        ],
        recommendedActivities: const [],
        restrictedActivities: const [],
      ),
    );
  }

  @override
  Future<DailyFortune> getPersonalized({
    required DateTime date,
    required Map<String, dynamic> chartData,
    CancelToken? cancelToken,
  }) => throw UnimplementedError();
}

class FakeArticleRepository extends ArticleRepository {
  FakeArticleRepository({this.empty = false}) : super(Dio());
  final bool empty;

  @override
  Future<ArticleCatalog> getCatalog({CancelToken? cancelToken}) async {
    if (empty) throw const ArticleException('offline');
    const featured = Article(
      id: '1',
      slug: 'cung-menh-la-gi',
      title: 'Cung Mệnh là gì? Cách đọc sao Chủ Mệnh',
      category: 'Tử Vi',
      summary: 's',
      content: [],
      readTime: '6 phút đọc',
      publishDate: '2026-01-01',
      author: 'a',
      imageUrl: '',
      tags: [],
      isFeatured: true,
    );
    return const ArticleCatalog(
      categories: ['Tử Vi'],
      articles: [featured],
      featured: featured,
    );
  }
}

class FakeNotifications implements NotificationRepository {
  FakeNotifications(this.count);
  final int count;

  @override
  Future<int> unreadCount({CancelToken? cancelToken}) async => count;
}

AuthSession fakeSession({String? birthDate = '1995-08-15', int coins = 1250}) =>
    AuthSession(
      token: 't',
      user: AuthUser(
        id: 'u1',
        email: 'tung@example.com',
        fullName: 'Nguyễn Văn Tùng',
        coinBalance: coins,
        isPremium: false,
        role: 'member',
        authProvider: 'credentials',
        birthDate: birthDate,
        savedChartsCount: 2,
      ),
    );

List<Override> homeOverrides({
  AuthSession? session,
  FakeFortuneRepository? fortune,
  bool emptyArticles = false,
  int unread = 1,
}) => [
  authControllerProvider.overrideWith(() => FakeAuth(session)),
  dailyFortuneRepositoryProvider.overrideWithValue(
    fortune ?? FakeFortuneRepository(),
  ),
  articleRepositoryProvider.overrideWithValue(
    FakeArticleRepository(empty: emptyArticles),
  ),
  notificationRepositoryProvider.overrideWithValue(FakeNotifications(unread)),
];

Widget homeApp({required List<Override> overrides}) => ProviderScope(
  overrides: overrides,
  child: const MaterialApp(home: Scaffold(body: HomePage())),
);
