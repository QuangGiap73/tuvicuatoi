import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/daily_fortune/data/daily_fortune_repository.dart';
import 'package:tuvicuatoi/features/daily_fortune/domain/daily_calendar.dart';
import 'package:tuvicuatoi/features/daily_fortune/domain/daily_fortune.dart';
import 'package:tuvicuatoi/features/daily_fortune/domain/fortune_hour.dart';
import 'package:tuvicuatoi/features/daily_fortune/domain/personal_fortune.dart';
import 'package:tuvicuatoi/features/daily_fortune/presentation/daily_fortune_page.dart';
import 'package:tuvicuatoi/features/horoscope/data/chart_repository.dart';
import 'package:tuvicuatoi/features/horoscope/domain/saved_chart.dart';
import 'package:tuvicuatoi/features/wallet/data/wallet_repository.dart';
import 'package:tuvicuatoi/features/wallet/domain/wallet_models.dart';

class FakeAuth extends AuthController {
  FakeAuth(this.session);
  final AuthSession? session;

  @override
  Future<AuthSession?> build() async => session;
}

AuthSession fakeSession() => const AuthSession(
  token: 't',
  user: AuthUser(
    id: 'u1',
    email: 'a@example.com',
    fullName: 'Nguyễn Văn Tùng',
    coinBalance: 250,
    isPremium: false,
    role: 'member',
    authProvider: 'credentials',
  ),
);

class FakeFortuneRepository implements DailyFortuneRepository {
  FakeFortuneRepository({this.fail = false});
  final bool fail;
  final calendarDates = <DateTime>[];
  final personalDates = <DateTime>[];

  @override
  Future<DailyFortune> getCalendar({
    required DateTime date,
    CancelToken? cancelToken,
  }) async {
    calendarDates.add(date);
    if (fail) throw DioException(requestOptions: RequestOptions());
    return DailyFortune(date: date, calendar: _calendar(date));
  }

  @override
  Future<DailyFortune> getPersonalized({
    required DateTime date,
    required Map<String, dynamic> chartData,
    CancelToken? cancelToken,
  }) async {
    personalDates.add(date);
    return DailyFortune(
      date: date,
      calendar: _calendar(date),
      personal: _personal(),
    );
  }
}

DailyCalendar _calendar(DateTime date) => DailyCalendar(
  solarDate: date,
  dayOfWeek: 'Thứ Hai',
  lunarDay: 13,
  lunarMonth: 11,
  lunarYear: 2026,
  isLeapMonth: false,
  canChiDay: 'Kỷ Tỵ',
  canChiMonth: 'Canh Tý',
  canChiYear: 'Bính Ngọ',
  canChiHour: 'Giáp Tý',
  dayNayin: 'Đại Lâm Mộc',
  dayElement: 'Mộc',
  solarTerm: 'Đông Chí',
  truc: const CalendarTruc(
    name: 'Chấp',
    type: 'Hoàng Đạo',
    quality: 'Tiểu Cát',
    summary: 'Nắm giữ, thi công, xây dựng.',
    goodFor: [],
    badFor: [],
  ),
  lunarMansion: const LunarMansion(
    name: 'Dực',
    element: 'Hỏa',
    animal: 'Xà',
    nature: 'Hung (Xấu)',
    description: 'Tránh xuất hành đường xa.',
  ),
  hours: const [
    FortuneHour(
      branch: 'Tý',
      time: '23:00 - 00:59',
      isAuspicious: false,
      starName: 'Hắc Đạo',
    ),
    FortuneHour(
      branch: 'Sửu',
      time: '01:00 - 02:59',
      isAuspicious: true,
      starName: 'Hoàng Đạo',
    ),
    FortuneHour(
      branch: 'Thìn',
      time: '07:00 - 08:59',
      isAuspicious: true,
      starName: 'Hoàng Đạo',
    ),
    FortuneHour(
      branch: 'Ngọ',
      time: '11:00 - 12:59',
      isAuspicious: true,
      starName: 'Hoàng Đạo',
    ),
  ],
  joyDirection: 'Đông Bắc',
  wealthDirection: 'Chính Nam',
  recommendedActivities: const ['Xây dựng', 'Trồng trọt'],
  restrictedActivities: const ['Mở kho xuất tiền'],
);

PersonalFortune _personal() => const PersonalFortune(
  chartName: 'Nguyễn Văn Tùng',
  birthYearCanChi: 'Ất Hợi',
  birthBranch: 'Hợi',
  destinyNayin: 'Tuyền Trung Thủy',
  destinyElement: 'Thủy',
  palaceName: 'Phụ Mẫu',
  palaceBranch: 'Ngọ',
  majorStars: [],
  dailyStars: [],
  branchRelationType: 'Bình Hòa',
  branchRelationDescription: 'Vận trình ổn định.',
  elementRelationType: 'Khắc Nhập',
  elementRelationDescription: 'Nên giữ sức khỏe.',
  mutagenStars: {'loc': MutagenStar(star: 'Thiên Đồng', palace: 'Tài Bạch')},
  overallScore: 84,
  overallRating: 'Thượng Cát',
  careerAdvice: 'Thuận ký kết, gặp đối tác.',
  wealthAdvice: 'Dễ có lộc nhỏ bất ngờ.',
  loveAdvice: 'Hòa nhã ấm áp.',
  healthAdvice: 'Ngủ sớm trước 23h.',
  luckyColor: 'Xanh Lam',
  luckyColorReason: 'Bồi đắp Thủy khí.',
  luckyDirection: 'Đông Nam',
  personalizedHours: [],
);

class FakeChartRepository extends ChartRepository {
  FakeChartRepository(this.charts) : super(Dio());
  final List<SavedChart> charts;

  @override
  Future<List<SavedChart>> getMyCharts({
    CancelToken? cancelToken,
    bool retainChartData = true,
  }) async => charts;
}

SavedChart fakeChart() => const SavedChart(
  id: 'c1',
  name: 'Lá số Tùng',
  gender: 'Nam',
  solarDate: '1995-08-15',
  lunarDate: '',
  createdAt: '',
  menh: 'Tuyền Trung Thủy',
  chartData: {
    'palaces': {'menh': {}},
  },
);

class FakeWalletRepository extends WalletRepository {
  FakeWalletRepository({this.claimable = true}) : super(Dio());
  final bool claimable;
  int checkIns = 0;

  @override
  Future<EarnCoinsInfo> getInfo({CancelToken? cancelToken}) async =>
      EarnCoinsInfo(
        balance: 250,
        hasCheckedInToday: !claimable,
        streakDays: 3,
        currentCheckInDay: claimable ? 4 : null,
        completedCheckInDays: const {1, 2, 3},
        hasExplicitCheckInSchedule: true,
        checkInDays: [
          for (var d = 1; d <= 7; d++)
            CheckInDay(day: d, rewardCoins: d == 7 ? 50 : 10),
        ],
        missions: const [],
      );

  @override
  Future<Map<String, dynamic>> checkIn({CancelToken? cancelToken}) async {
    checkIns++;
    return {'message': 'Điểm danh thành công.'};
  }
}

List<Override> dailyOverrides({
  AuthSession? session,
  FakeFortuneRepository? fortune,
  List<SavedChart> charts = const [],
  FakeWalletRepository? wallet,
}) => [
  authControllerProvider.overrideWith(() => FakeAuth(session)),
  dailyFortuneRepositoryProvider.overrideWithValue(
    fortune ?? FakeFortuneRepository(),
  ),
  chartRepositoryProvider.overrideWithValue(FakeChartRepository(charts)),
  walletRepositoryProvider.overrideWithValue(wallet ?? FakeWalletRepository()),
];

Widget dailyApp(List<Override> overrides) => ProviderScope(
  overrides: overrides,
  child: const MaterialApp(home: Scaffold(body: DailyFortunePage())),
);
