import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/horoscope/data/chart_repository.dart';
import 'package:tuvicuatoi/features/horoscope/domain/chart_request.dart';
import 'package:tuvicuatoi/features/horoscope/domain/chart_result.dart';
import 'package:tuvicuatoi/features/horoscope/presentation/horoscope_page.dart';
import 'package:tuvicuatoi/features/wallet/data/wallet_repository.dart';

import '../daily_fortune/daily_page_harness.dart';

class _FakeCharts extends ChartRepository {
  _FakeCharts() : super(Dio());
  final requests = <ChartRequest>[];

  @override
  Future<ChartResult> generate(
    ChartRequest request, {
    CancelToken? cancelToken,
  }) async {
    requests.add(request);
    return ChartResult.fromJson({'id': 'c1', 'fullName': request.name});
  }
}

class _FakeWallet extends WalletRepository {
  _FakeWallet() : super(Dio());
  var recorded = 0;

  @override
  Future<void> recordChartCreation({CancelToken? cancelToken}) async =>
      recorded++;
}

const _session = AuthSession(
  token: 't',
  user: AuthUser(
    id: 'u1',
    email: 'a@b.vn',
    fullName: 'Nguyễn Hoàng Tùng',
    coinBalance: 90,
    isPremium: false,
    role: 'member',
    authProvider: 'credentials',
    birthDate: '2004-08-23',
    birthTime: '14:10',
    gender: 'Nam',
  ),
);

late _FakeCharts _charts;
late _FakeWallet _wallet;

Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(362, 1000) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _charts = _FakeCharts();
  _wallet = _FakeWallet();
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(
        path: '/start',
        builder: (_, _) => Scaffold(
          body: Center(
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => context.push(AppRoute.createChart),
                child: const Text('MỞ'),
              ),
            ),
          ),
        ),
      ),
      GoRoute(
        path: AppRoute.createChart,
        builder: (_, _) => const HoroscopePage(),
      ),
      GoRoute(
        path: AppRoute.chartResult,
        builder: (_, _) => const Scaffold(body: Text('KẾT QUẢ')),
      ),
      GoRoute(
        path: AppRoute.myCharts,
        builder: (_, _) => const Scaffold(body: Text('LÁ SỐ ĐÃ LƯU')),
      ),
    ],
  );
  final List<Override> overrides = [
    authControllerProvider.overrideWith(() => FakeAuth(_session)),
    chartRepositoryProvider.overrideWithValue(_charts),
    walletRepositoryProvider.overrideWithValue(_wallet),
  ];
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await ProviderScope.containerOf(
    tester.element(find.byType(Scaffold).first),
  ).read(authControllerProvider.future);
  await tester.tap(find.text('MỞ'));
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await _settle(tester);
}

Future<void> _end(WidgetTester tester) => tester.pumpWidget(const SizedBox());

void main() {
  testWidgets('hiện form điền sẵn từ hồ sơ, kèm dòng quy đổi Âm lịch', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Lập Lá Số Tử Vi Mới'), findsOneWidget);
    expect(find.text('Lá số đã lưu'), findsOneWidget);
    expect(find.text('KHAI LẬP THIÊN BÀN'), findsOneWidget);
    expect(find.text('Nguyễn Hoàng Tùng'), findsOneWidget);
    expect(find.text('23 / 08 / 2004'), findsOneWidget);
    expect(find.text('Quy đổi Âm lịch: 08/07 Giáp Thân'), findsOneWidget);
    expect(find.text('Giờ Mùi (13:00 – 14:59)'), findsOneWidget);
    expect(find.text('Tháng nhuận'), findsNothing);
    final year = DateTime.now().year;
    expect(find.textContaining('$year ('), findsOneWidget);
    expect(find.textContaining('tuổi âm'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('Âm Lịch đổi ô ngày sang ngày âm và hiện ô Tháng nhuận', (
    tester,
  ) async {
    await _pump(tester);
    await _tap(tester, 'Âm Lịch');
    expect(find.text('08 / 07 / Giáp Thân'), findsOneWidget);
    expect(find.text('Quy đổi Dương lịch: 23/08/2004'), findsOneWidget);
    expect(find.text('Tháng nhuận'), findsOneWidget);
    await _tap(tester, 'Dương Lịch');
    expect(find.text('23 / 08 / 2004'), findsOneWidget);
    expect(find.text('Tháng nhuận'), findsNothing);
    await _end(tester);
  });

  testWidgets('chip Người thân xoá trống form, Thông tin của tôi khôi phục', (
    tester,
  ) async {
    await _pump(tester);
    await _tap(tester, 'Người thân');
    expect(find.text('Nguyễn Hoàng Tùng'), findsNothing);
    expect(find.text('Chọn ngày sinh'), findsOneWidget);
    expect(find.text('Chọn giờ sinh'), findsOneWidget);
    await _tap(tester, 'Thông tin của tôi');
    expect(find.text('Nguyễn Hoàng Tùng'), findsOneWidget);
    expect(find.text('23 / 08 / 2004'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('thiếu thông tin thì báo lỗi và không gọi máy chủ', (
    tester,
  ) async {
    await _pump(tester);
    await _tap(tester, 'Người thân');
    await _tap(tester, 'AN SAO LẬP LÁ SỐ');
    expect(find.text('Vui lòng nhập họ và tên đương số.'), findsOneWidget);
    expect(_charts.requests, isEmpty);
    await _end(tester);
  });

  testWidgets('An sao: gửi đúng yêu cầu, ghi nhận nhiệm vụ rồi mở kết quả', (
    tester,
  ) async {
    await _pump(tester);
    await _tap(tester, 'AN SAO LẬP LÁ SỐ');
    expect(_charts.requests, hasLength(1));
    expect(_charts.requests.single.toJson(), {
      'name': 'Nguyễn Hoàng Tùng',
      'gender': 'Nam',
      'day': 23,
      'month': 8,
      'year': 2004,
      'hour': 13,
      'calendarType': 'solar',
    });
    expect(_charts.requests.single.viewYear, DateTime.now().year);
    expect(_wallet.recorded, 1);
    expect(find.text('KẾT QUẢ'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('nút Lá số đã lưu mở bảng Đổi Nhanh Lá Số, "+ Lập Lá Số Mới" '
      'chỉ đóng bảng vì đang ở form lập lá số', (tester) async {
    await _pump(tester);
    await _tap(tester, 'Lá số đã lưu');
    expect(find.text('Đổi Nhanh Lá Số'), findsOneWidget);
    expect(find.text('KHO LÁ SỐ ĐÃ LƯU'), findsOneWidget);
    await tester.tap(find.text('+ Lập Lá Số Mới'));
    await _settle(tester);
    expect(find.text('Đổi Nhanh Lá Số'), findsNothing);
    expect(find.text('Lập Lá Số Tử Vi Mới'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('nút năm sau tăng năm xem', (tester) async {
    await _pump(tester);
    final year = DateTime.now().year;
    await tester.ensureVisible(find.bySemanticsLabel('Năm sau'));
    await tester.tap(find.bySemanticsLabel('Năm sau'));
    await _settle(tester);
    expect(find.textContaining('${year + 1} ('), findsOneWidget);
    await _end(tester);
  });
}
