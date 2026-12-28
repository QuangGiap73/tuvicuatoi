import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/horoscope/domain/chart_result.dart';
import 'package:tuvicuatoi/features/horoscope/domain/saved_chart.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_enums.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_viewer.dart';
import 'package:tuvicuatoi/features/palm/presentation/palm_open_for_viewer.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_viewer_providers.dart';
import 'package:tuvicuatoi/features/palm/presentation/widgets/palm_chart_strip.dart';

import 'palm_fakes.dart';

const _chart = SavedChart(
  id: 'c1',
  name: 'Lá Số Mẹ',
  gender: 'Nữ',
  solarDate: '10/03/1970',
  lunarDate: '',
  createdAt: '',
  menh: 'Sơn Hạ Hỏa',
);

const _noGender = SavedChart(
  id: 'c2',
  name: 'Lá Số Bạn',
  gender: '',
  solarDate: '',
  lunarDate: '',
  createdAt: '',
);

void main() {
  group('PalmViewer.fromChartResult', () {
    ChartResult result(Map<String, dynamic> extra) => ChartResult.fromJson({
      'id': 'r1',
      'fullName': 'Lá số Nguyễn Văn An',
      'gender': 'Nam',
      'solarDate': '15/08/1995',
      'menh': 'Sơn Đầu Hỏa',
      'palaces': <String, dynamic>{},
      ...extra,
    });

    test('lá số chưa lưu: lấy tên, giới tính, ngày sinh, mệnh từ kết quả', () {
      final viewer = PalmViewer.fromChartResult(result({}));
      expect(viewer.key, 'r1');
      expect(viewer.name, 'Nguyễn Văn An');
      expect(viewer.gender, PalmGender.male);
      expect(viewer.birth?.year, 1995);
      expect(viewer.menh, 'Sơn Đầu Hỏa');
      expect(viewer.isReady, isTrue);
    });

    test('lá số đã lưu: dùng mã lá số đã lưu làm khóa', () {
      final viewer = PalmViewer.fromChartResult(result({}), chartId: 'saved-9');
      expect(viewer.key, 'saved-9');
    });
  });

  group('người được xem chỉ tay', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
        ],
      );
      addTearDown(container.dispose);
      container
        ..listen(palmViewerProvider, (_, _) {})
        ..listen(palmViewerOverrideProvider, (_, _) {});
    });

    Future<void> ready() => container.read(authControllerProvider.future);

    test('lá số đưa sang thắng hồ sơ của tôi', () async {
      await ready();
      expect(container.read(palmViewerProvider)?.isOwn, isTrue);
      container
          .read(palmViewerOverrideProvider.notifier)
          .use(PalmViewer.fromChart(_chart));
      expect(container.read(palmViewerProvider)?.name, 'Mẹ');
    });

    test('chọn lại trong bảng "Đổi" thì bỏ người đưa sang', () async {
      await ready();
      container
          .read(palmViewerOverrideProvider.notifier)
          .use(PalmViewer.fromChart(_chart));
      container.read(palmViewerChoiceProvider.notifier).select(null);
      expect(container.read(palmViewerOverrideProvider), isNull);
      expect(container.read(palmViewerProvider)?.isOwn, isTrue);
    });
  });

  group('dải "Xem chỉ tay"', () {
    Future<void> pumpStrip(
      WidgetTester tester,
      PalmViewer viewer,
      VoidCallback onTap,
    ) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 288,
            child: PalmChartStrip(viewer: viewer, onTap: onTap),
          ),
        ),
      ),
    );

    testWidgets('hiện tên người và bấm được', (tester) async {
      var taps = 0;
      await pumpStrip(tester, PalmViewer.fromChart(_chart), () => taps++);
      expect(find.text('Xem chỉ tay của Mẹ'), findsOneWidget);
      expect(find.textContaining('Dùng sẵn giới tính'), findsOneWidget);
      await tester.tap(find.byType(PalmChartStrip));
      expect(taps, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('thiếu giới tính: báo cần bổ sung', (tester) async {
      await pumpStrip(tester, PalmViewer.fromChart(_noGender), () {});
      expect(find.textContaining('chưa có giới tính'), findsOneWidget);
    });
  });

  group('mở Tuệ Chỉ từ lá số', () {
    late ProviderContainer container;

    Future<void> pump(WidgetTester tester, {required PalmViewer viewer}) async {
      container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
        ],
      );
      addTearDown(container.dispose);
      await tester.runAsync(
        () => container.read(authControllerProvider.future),
      );
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Consumer(
              builder: (context, ref, _) => Scaffold(
                body: TextButton(
                  onPressed: () => openPalmForViewer(context, ref, viewer),
                  child: const Text('mở'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: AppRoute.palm,
            builder: (_, _) => const Scaffold(body: Text('trang chỉ tay')),
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
    }

    testWidgets('đủ thông tin: chọn người xem rồi mở trang chỉ tay', (
      tester,
    ) async {
      await pump(tester, viewer: PalmViewer.fromChart(_chart));
      await tester.tap(find.text('mở'));
      await tester.pumpAndSettle();
      expect(find.text('trang chỉ tay'), findsOneWidget);
      expect(container.read(palmViewerOverrideProvider)?.key, 'c1');
    });

    testWidgets('thiếu giới tính: báo lý do, không chuyển trang', (
      tester,
    ) async {
      await pump(tester, viewer: PalmViewer.fromChart(_noGender));
      await tester.tap(find.text('mở'));
      await tester.pumpAndSettle();
      expect(find.text('trang chỉ tay'), findsNothing);
      expect(find.textContaining('chưa có giới tính'), findsOneWidget);
      expect(container.read(palmViewerOverrideProvider), isNull);
    });
  });
}
