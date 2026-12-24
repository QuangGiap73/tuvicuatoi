import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:tuvicuatoi/core/settings/app_settings_store.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/wallet/domain/earn_check_in_view.dart';
import 'package:tuvicuatoi/features/wallet/domain/earn_models.dart';
import 'package:tuvicuatoi/features/wallet/domain/wallet_models.dart';
import 'package:tuvicuatoi/features/wallet/data/wallet_repository.dart';
import 'package:tuvicuatoi/features/wallet/presentation/earn/earn_actions.dart';
import 'package:tuvicuatoi/features/wallet/presentation/earn/earn_coins_page.dart';
import 'package:tuvicuatoi/features/wallet/presentation/providers/earn_providers.dart';
import 'package:tuvicuatoi/features/wallet/presentation/wallet_controller.dart';

import '../daily_fortune/daily_page_harness.dart';

class _MemoryStore implements AppSettingsStore {
  final data = <String, String>{};
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

/// Ví giả có nhiệm vụ, mã mời và hạn mức video; điểm danh xong thì lần tải
/// sau báo đã điểm danh.
class _EarnRepo extends FakeWalletRepository {
  _EarnRepo({this.checkedIn = false, this.adRemaining = 3});

  bool checkedIn;
  int adRemaining;
  int infoCalls = 0;
  int adCalls = 0;

  @override
  Future<EarnCoinsInfo> getInfo({CancelToken? cancelToken}) async {
    infoCalls++;
    return EarnCoinsInfo.fromJson({
      'success': true,
      'balance': 250,
      'hasCheckedInToday': checkedIn,
      'streakDays': checkedIn ? 4 : 3,
      'currentCheckInDay': checkedIn ? null : 4,
      'completedCheckInDays': checkedIn ? [1, 2, 3, 4] : [1, 2, 3],
      'checkInDays': [
        for (var d = 1; d <= 7; d++)
          {'day': d, 'reward_coins': d == 7 ? 50 : 10},
      ],
      'missions': [
        {
          'code': 'CREATE_CHART',
          'title': 'Lập lá số đầu tiên',
          'description': 'Tạo một lá số Tử Vi.',
          'rewardCoins': 30,
          'actionType': 'NAVIGATE_CREATE',
        },
      ],
      'referralInfo': {
        'referralCode': 'TUVI2026TUNG',
        'rewardPerInvite': 50,
        'totalInvited': 2,
      },
    });
  }

  @override
  Future<RewardedAdConfig> getAdConfig({CancelToken? cancelToken}) async {
    adCalls++;
    return RewardedAdConfig(
      isEnabled: true,
      rewardCoins: 15,
      dailyLimit: 5,
      watchedToday: 5 - adRemaining,
      remainingToday: adRemaining,
      minWatchSeconds: 15,
    );
  }

  @override
  Future<Map<String, dynamic>> checkIn({CancelToken? cancelToken}) async {
    checkIns++;
    checkedIn = true;
    return {'message': 'Điểm danh thành công.'};
  }
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  bool signedIn = true,
  _EarnRepo? repo,
  List<Override> extra = const [],
}) async {
  tester.view.physicalSize = const Size(362 * 2, 1500 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const EarnCoinsPage()),
      GoRoute(
        path: '/login',
        builder: (_, _) => const Scaffold(body: Text('TRANG ĐĂNG NHẬP')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          () => FakeAuth(signedIn ? fakeSession() : null),
        ),
        walletRepositoryProvider.overrideWithValue(repo ?? _EarnRepo()),
        appSettingsStoreProvider.overrideWithValue(_MemoryStore()),
        ...extra,
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
  return ProviderScope.containerOf(tester.element(find.byType(EarnCoinsPage)));
}

Future<void> _unmount(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox());

void main() {
  group('EarnCheckInView / ReferralInfo', () {
    test('ô ngày, chuỗi và thưởng tính từ dữ liệu máy chủ', () async {
      final info = await _EarnRepo().getInfo();
      final view = EarnCheckInView.of(info)!;

      expect(view.dayCount, 7);
      expect(view.streak, 3);
      expect(view.claimableReward, 10);
      expect(view.bonusReward, 50);
      expect(view.cells.map((c) => c.status).take(4), [
        CheckInDayStatus.completed,
        CheckInDayStatus.completed,
        CheckInDayStatus.completed,
        CheckInDayStatus.current,
      ]);
      expect(info.referral.code, 'TUVI2026TUNG');
      expect(info.referral.rewardPerInvite, 50);
      expect(info.referral.totalInvited, 2);
    });

    test('đã điểm danh hôm nay thì không còn thưởng để nhận', () async {
      final info = await _EarnRepo(checkedIn: true).getInfo();
      final view = EarnCheckInView.of(info)!;
      expect(view.hasCheckedInToday, isTrue);
      expect(view.claimableReward, isNull);
    });

    test('thiếu referralInfo thì mã rỗng, không bịa', () {
      final info = EarnCoinsInfo.fromJson({'balance': 1});
      expect(info.referral.hasCode, isFalse);
      expect(EarnCheckInView.of(info), isNull);
    });
  });

  group('EarnCoinsPage', () {
    testWidgets('khách: mời đăng nhập, không gọi máy chủ', (tester) async {
      final repo = _EarnRepo();
      await _pump(tester, signedIn: false, repo: repo);

      expect(find.text('Đăng nhập để kiếm Xu'), findsOneWidget);
      expect(repo.infoCalls, 0);
      expect(repo.adCalls, 0);
      await tester.tap(find.text('Đăng nhập'));
      await tester.pumpAndSettle();
      expect(find.text('TRANG ĐĂNG NHẬP'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('đã đăng nhập: đủ các khối theo thiết kế', (tester) async {
      await _pump(tester);

      expect(find.text('Kiếm Xu Miễn Phí'), findsOneWidget);
      expect(find.text('250 Xu'), findsOneWidget);
      expect(find.text('Điểm Danh Tích Lộc 7 Ngày'), findsOneWidget);
      expect(find.text('Chuỗi Điểm Danh Tuần Này'), findsOneWidget);
      expect(
        find.text('Đủ 7 ngày liên tiếp nhận thưởng lớn +50 Xu'),
        findsOneWidget,
      );
      expect(find.text('Ngày 3 / 7'), findsOneWidget);
      expect(find.text('Điểm Danh Ngay (+10 Xu)'), findsOneWidget);
      expect(find.text('NHIỆM VỤ HẰNG NGÀY'), findsOneWidget);
      expect(find.text('Xem Video Ngắn'), findsOneWidget);
      expect(find.text('Còn 3/5 lượt hôm nay · +15 Xu / lượt'), findsOneWidget);
      expect(find.text('Lập lá số đầu tiên'), findsOneWidget);
      expect(find.text('+30 Xu'), findsOneWidget);
      expect(find.text('Mời Bạn Hữu Nhận +50 Xu'), findsOneWidget);
      expect(find.text('Đã mời: 2'), findsOneWidget);
      expect(find.text('TUVI2026TUNG'), findsOneWidget);
      expect(find.byType(QrImageView), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('điểm danh: gọi máy chủ một lần rồi khóa nút', (tester) async {
      final repo = _EarnRepo();
      await _pump(tester, repo: repo);

      await tester.tap(find.text('Điểm Danh Ngay (+10 Xu)'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }

      expect(repo.checkIns, 1);
      expect(find.text('Đã Điểm Danh Hôm Nay'), findsOneWidget);
      expect(find.text('Ngày 4 / 7'), findsOneWidget);
      await tester.tap(find.text('Đã Điểm Danh Hôm Nay'));
      await tester.pump();
      expect(repo.checkIns, 1, reason: 'nút đã khóa');
      await _unmount(tester);
    });

    testWidgets('điểm danh chỉ dựng lại khối điểm danh', (tester) async {
      await _pump(tester);
      final rebuilt = <String>{};
      debugOnRebuildDirtyWidget = (element, builtOnce) {
        rebuilt.add(element.widget.runtimeType.toString());
      };
      addTearDown(() => debugOnRebuildDirtyWidget = null);

      await tester.tap(find.text('Điểm Danh Ngay (+10 Xu)'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      debugOnRebuildDirtyWidget = null;

      expect(rebuilt, contains('EarnCheckInCard'));
      expect(
        rebuilt.intersection({
          'EarnVideoCard',
          'EarnInviteCard',
          'EarnMissions',
        }),
        isEmpty,
        reason: 'các khối khác không đổi: $rebuilt',
      );
      await _unmount(tester);
    });

    testWidgets('tải lại với dữ liệu y hệt không dựng lại khối nào', (
      tester,
    ) async {
      final container = await _pump(tester);
      final rebuilt = <String>{};
      debugOnRebuildDirtyWidget = (element, builtOnce) {
        rebuilt.add(element.widget.runtimeType.toString());
      };
      addTearDown(() => debugOnRebuildDirtyWidget = null);

      container.invalidate(rewardedAdConfigProvider);
      await container
          .read(walletControllerProvider.notifier)
          .refresh(quietly: true);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      debugOnRebuildDirtyWidget = null;

      expect(
        rebuilt.intersection({
          'EarnCheckInCard',
          'EarnVideoCard',
          'EarnInviteCard',
          'EarnMissions',
          'EarnMissionTile',
          'CheckInDayCell',
        }),
        isEmpty,
        reason: 'dựng lại thừa: $rebuilt',
      );
      await _unmount(tester);
    });

    testWidgets('Sao chép ghi mã vào clipboard', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await _pump(tester);

      await tester.tap(find.text('Sao chép'));
      await tester.pump();

      expect(copied, 'TUVI2026TUNG');
      expect(find.textContaining('Đã sao chép mã mời'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('Chia sẻ gửi lời mời kèm mã', (tester) async {
      String? shared;
      await _pump(
        tester,
        extra: [
          shareTextProvider.overrideWithValue((text) async => shared = text),
        ],
      );

      await tester.tap(find.text('Chia Sẻ Mã Mời'));
      await tester.pump();

      expect(shared, contains('TUVI2026TUNG'));
      expect(shared, contains('+50 Xu'));
      await _unmount(tester);
    });

    testWidgets('Xem Ngay báo sắp có, hết lượt thì khóa nút', (tester) async {
      await _pump(tester);
      await tester.tap(find.text('Xem Ngay'));
      await tester.pump();
      expect(find.textContaining('sẽ ra mắt'), findsOneWidget);
      await _unmount(tester);

      await _pump(tester, repo: _EarnRepo(adRemaining: 0));
      expect(
        find.text('Hôm nay đã xem đủ 5 lượt. · +15 Xu / lượt'),
        findsOneWidget,
      );
      await tester.tap(find.text('Xem Ngay'));
      await tester.pump();
      expect(find.textContaining('sẽ ra mắt'), findsNothing);
      await _unmount(tester);
    });
  });
}
