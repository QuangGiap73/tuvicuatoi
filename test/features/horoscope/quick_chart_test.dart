import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/core/birth/birth_profile.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/horoscope/domain/quick_chart.dart';
import 'package:tuvicuatoi/features/horoscope/domain/saved_chart.dart';
import 'package:tuvicuatoi/features/horoscope/presentation/controllers/my_charts_controller.dart';
import 'package:tuvicuatoi/features/horoscope/presentation/state/my_charts_state.dart';
import 'package:tuvicuatoi/features/horoscope/presentation/widgets/quick_chart_sheet.dart';

import '../daily_fortune/daily_page_harness.dart';

SavedChart _chart(
  String id,
  String name,
  String solar,
  String hour, {
  String gender = 'Nam',
}) => SavedChart(
  id: id,
  name: 'Lá Số $name 2000',
  gender: gender,
  solarDate: solar,
  lunarDate: '',
  createdAt: '',
  hourBranch: hour,
);

final _tung = _chart('c1', 'Nguyễn Hoàng Tùng', '2004-08-23', 'Mùi');
final _anh = _chart('c2', 'Nguyễn Minh Anh', '14/03/2006', 'Tý', gender: 'Nữ');

void main() {
  group('buildQuickChartEntries', () {
    const date = BirthDate(day: 23, month: 8, year: 2004);

    test('lá số trùng hồ sơ là lá số chính và được đưa lên đầu', () {
      final entries = buildQuickChartEntries(
        [_anh, _tung],
        profileDate: date,
        profileHour: BirthHour.mui,
      );
      expect(entries.map((e) => e.chart.id), ['c1', 'c2']);
      expect(entries[0].isMain, isTrue);
      expect(entries[0].title, 'Nguyễn Hoàng Tùng');
      expect(entries[0].initial, 'T');
      expect(entries[0].subtitle, '23/08/2004 · Giờ Mùi · Lá số chính');
      expect(entries[1].isMain, isFalse);
      expect(entries[1].initial, 'A');
      expect(entries[1].subtitle, '14/03/2006 · Giờ Tý · Người thân');
    });

    test('khác giờ sinh với hồ sơ thì không phải lá số chính', () {
      final entries = buildQuickChartEntries(
        [_tung],
        profileDate: date,
        profileHour: BirthHour.ty,
      );
      expect(entries.single.isMain, isFalse);
    });

    test(
      'hồ sơ chưa khai ngày sinh: không có lá số chính, nhãn là giới tính',
      () {
        final entries = buildQuickChartEntries([_tung, _anh]);
        expect(entries.every((e) => !e.isMain), isTrue);
        expect(entries.map((e) => e.chart.id), [
          'c1',
          'c2',
        ], reason: 'giữ thứ tự');
        expect(entries[0].subtitle, '23/08/2004 · Giờ Mùi · Nam');
        expect(entries[1].subtitle, '14/03/2006 · Giờ Tý · Nữ');
      },
    );

    test('thiếu giờ sinh hoặc ngày sinh thì bỏ phần đó khỏi dòng phụ', () {
      final entries = buildQuickChartEntries([_chart('c3', 'An', '', '')]);
      expect(entries.single.subtitle, 'Nam');
    });
  });

  group('BS-07 sheet', () {
    late QuickChartChoice? result;
    late int loads;

    Future<void> pumpSheet(
      WidgetTester tester, {
      required MyChartsState charts,
      AuthSession? session,
      String? currentChartId,
    }) async {
      tester.view.physicalSize = const Size(362, 900) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.runAsync(HeritageArt.preload);
      result = null;
      loads = 0;
      final List<Override> overrides = [
        authControllerProvider.overrideWith(
          () => FakeAuth(
            session ??
                const AuthSession(
                  token: 't',
                  user: AuthUser(
                    id: 'u1',
                    email: 'a@b.vn',
                    fullName: 'Nguyễn Hoàng Tùng',
                    coinBalance: 1,
                    isPremium: false,
                    role: 'member',
                    authProvider: 'credentials',
                    birthDate: '2004-08-23',
                    birthTime: '14:10',
                  ),
                ),
          ),
        ),
        myChartsControllerProvider.overrideWith(
          () => _FakeMyCharts(charts, () => loads++),
        ),
      ];
      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () async => result = await showQuickChartSheet(
                      context,
                      currentChartId: currentChartId,
                    ),
                    child: const Text('MỞ'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await ProviderScope.containerOf(
        tester.element(find.byType(Scaffold)),
      ).read(authControllerProvider.future);
      await tester.tap(find.text('MỞ'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> end(WidgetTester tester) =>
        tester.pumpWidget(const SizedBox());

    testWidgets('hiện kho lá số, lá số chính và nhãn Đang xem', (tester) async {
      await pumpSheet(
        tester,
        charts: MyChartsState(charts: [_anh, _tung]),
        currentChartId: 'c1',
      );
      expect(find.text('Đổi Nhanh Lá Số'), findsOneWidget);
      expect(find.text('KHO LÁ SỐ ĐÃ LƯU'), findsOneWidget);
      expect(find.text('Nguyễn Hoàng Tùng'), findsOneWidget);
      expect(find.text('Nguyễn Minh Anh'), findsOneWidget);
      expect(find.textContaining('Lá số chính'), findsOneWidget);
      expect(find.textContaining('Người thân'), findsOneWidget);
      expect(find.text('Đang xem'), findsOneWidget);
      // Lá số chính đứng trước dù API trả sau.
      expect(
        tester.getTopLeft(find.text('Nguyễn Hoàng Tùng')).dy,
        lessThan(tester.getTopLeft(find.text('Nguyễn Minh Anh')).dy),
      );
      await end(tester);
    });

    testWidgets('chạm một lá số trả về lá số đó', (tester) async {
      await pumpSheet(tester, charts: MyChartsState(charts: [_anh, _tung]));
      await tester.tap(find.text('Nguyễn Minh Anh'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect((result as QuickChartPicked).chart.id, 'c2');
      await end(tester);
    });

    testWidgets('"+ Lập Lá Số Mới" trả về yêu cầu lập mới', (tester) async {
      await pumpSheet(tester, charts: MyChartsState(charts: [_tung]));
      await tester.tap(find.text('+ Lập Lá Số Mới'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(result, isA<QuickChartCreate>());
      await end(tester);
    });

    testWidgets('"Đóng" đóng sheet và không chọn gì', (tester) async {
      await pumpSheet(tester, charts: MyChartsState(charts: [_tung]));
      await tester.tap(find.text('Đóng'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Đổi Nhanh Lá Số'), findsNothing);
      expect(result, isNull);
      await end(tester);
    });

    testWidgets('kho trống hiện lời mời lập lá số', (tester) async {
      await pumpSheet(tester, charts: const MyChartsState());
      expect(find.textContaining('Chưa có lá số nào được lưu'), findsOneWidget);
      expect(find.text('+ Lập Lá Số Mới'), findsOneWidget);
      await end(tester);
    });

    testWidgets('lỗi tải có nút Thử lại gọi tải lại kho', (tester) async {
      await pumpSheet(
        tester,
        charts: const MyChartsState(errorMessage: 'Không có mạng'),
      );
      expect(find.text('Không có mạng'), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      await tester.pump();
      expect(loads, 1);
      await end(tester);
    });
  });
}

class _FakeMyCharts extends MyChartsController {
  _FakeMyCharts(this._initial, this._onLoad);

  final MyChartsState _initial;
  final void Function() _onLoad;

  @override
  MyChartsState build() => _initial;

  @override
  Future<void> load() async => _onLoad();
}
