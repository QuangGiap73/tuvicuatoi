import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/features/interpretation/domain/interpretation_models.dart';
import 'package:tuvicuatoi/features/interpretation/domain/section_content.dart';
import 'package:tuvicuatoi/features/interpretation/presentation/controllers/interpretation_controller.dart';
import 'package:tuvicuatoi/features/interpretation/presentation/interpretation_page.dart';
import 'package:tuvicuatoi/features/interpretation/presentation/providers/reader_providers.dart';
import 'package:tuvicuatoi/features/interpretation/presentation/providers/reading_catalog_providers.dart';
import 'package:tuvicuatoi/features/interpretation/presentation/state/interpretation_state.dart';

const _chartId = 'chart-1';

ReadingSection _section(
  String group,
  String slug,
  String title, {
  int cost = 100,
  String subtitle = '',
}) => ReadingSection(
  id: '$group/$slug',
  groupSlug: group,
  groupTitle: group,
  sectionSlug: slug,
  title: title,
  subtitle: subtitle,
  summary: '',
  iconName: '',
  coinCost: cost,
  order: 1,
);

final _overviewA = _section(
  'tong_quan_ban_menh',
  'ban_menh_va_than',
  'Bản mệnh và thân',
  subtitle: 'Tổng quan bản mệnh',
);
final _overviewB = _section(
  'tong_quan_ban_menh',
  'am_duong_ngu_hanh',
  'Âm dương ngũ hành',
);
final _menh = _section('chi_tiet_12_cung', 'cung_menh', 'Cung Mệnh');
final _taiBach = _section('chi_tiet_12_cung', 'cung_tai_bach', 'Cung Tài Bạch');
final _daiVan = _section('dai_van_tieu_han', 'dai_van_10_nam', 'Đại vận');

String _key(ReadingSection s, {String mode = 'chuyen-sau'}) =>
    '$_chartId:${s.groupSlug}:${s.sectionSlug}:$mode';

InterpretationState _state({
  bool withChart = true,
  bool withContent = false,
  Set<ReadingSection> unlocked = const {},
  InterpretationTab tab = InterpretationTab.overview,
}) => InterpretationState(
  context: withChart
      ? const InterpretationChartContext(
          name: 'Lá số thử',
          chartId: _chartId,
          chartData: {
            'palaces': {
              'Ty': {
                'id': 'Ty',
                'name': 'MỆNH',
                'mainStars': [
                  {'name': 'Vũ Khúc', 'tag': '(M)'},
                ],
              },
            },
          },
        )
      : null,
  selectedTab: tab,
  contentByMode: withContent
      ? const {
          InterpretationMode.deep: InterpretationData(
            personalityCore: 'Nội dung luận giải đầy đủ của mục này.',
            fieldSources: {
              'personalityCore': ContentSource.savedInterpretation,
            },
          ),
        }
      : const {},
  sections: withChart ? [_overviewA, _overviewB, _menh, _taiBach, _daiVan] : [],
  canonicalUnlockedKeys: {
    for (final s in unlocked)
      ReadingSectionKey(
        chartId: _chartId,
        mode: InterpretationMode.deep,
        groupSlug: s.groupSlug,
        sectionSlug: s.sectionSlug,
      ),
  },
);

/// Controller giả: giữ nguyên state ban đầu, không gọi mạng.
class _FakeController extends InterpretationController {
  _FakeController(this.initial);
  final InterpretationState initial;

  @override
  InterpretationState build() => initial;

  void set(InterpretationState value) => state = value;
}

Future<void> _pump(WidgetTester tester, List<Override> overrides) async {
  tester.view.physicalSize = const Size(362 * 2, 900 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const InterpretationPage()),
      GoRoute(
        path: AppRoute.reading,
        builder: (_, _) => const Scaffold(body: Text('MAN DOC')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _unmount(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox());

void main() {
  testWidgets('hiện tiến độ, chip nhóm có số mục và thẻ của nhóm đang chọn', (
    tester,
  ) async {
    await _pump(tester, [
      interpretationControllerProvider.overrideWith(
        () =>
            _FakeController(_state(unlocked: {_overviewA}, withContent: true)),
      ),
    ]);

    expect(find.text('Luận Giải Lá Số (35 Mục)'), findsOneWidget);
    expect(find.text('Đã mở 1 / 5 mục'), findsOneWidget);
    expect(find.text('Tổng Quan (2)'), findsOneWidget);
    expect(find.text('12 Cung (2)'), findsOneWidget);
    // Hàng chip cuộn ngang nên chip thứ 3 có thể nằm ngoài khung nhìn.
    expect(find.text('Vận Hạn (1)', skipOffstage: false), findsOneWidget);
    expect(find.text('TỔNG QUAN BẢN MỆNH'), findsOneWidget);
    expect(find.text('Bản mệnh và thân'), findsOneWidget);
    expect(find.text('Đọc ngay'), findsOneWidget);
    expect(find.text('100 Xu'), findsOneWidget);
    expect(find.text('Cung Mệnh'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('đã trả quyền đọc nhưng chưa có nội dung: báo đang đồng bộ', (
    tester,
  ) async {
    await _pump(tester, [
      interpretationControllerProvider.overrideWith(
        () => _FakeController(_state(unlocked: {_overviewA})),
      ),
    ]);

    expect(find.text('Đang đồng bộ…'), findsOneWidget);
    expect(find.text('Đọc ngay'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('đổi chip sang 12 Cung hiện chính tinh lấy từ lá số', (
    tester,
  ) async {
    await _pump(tester, [
      interpretationControllerProvider.overrideWith(
        () => _FakeController(_state()),
      ),
    ]);

    await tester.tap(find.text('12 Cung (2)'));
    await tester.pump();

    expect(find.text('12 CUNG'), findsOneWidget);
    expect(find.text('Cung Mệnh'), findsOneWidget);
    expect(find.text('Vũ Khúc (M)'), findsOneWidget);
    expect(find.text('Bản mệnh và thân'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('chạm một thẻ mở màn đọc toàn trang đúng mục đó', (tester) async {
    await _pump(tester, [
      interpretationControllerProvider.overrideWith(
        () => _FakeController(_state()),
      ),
    ]);

    await tester.tap(find.text('Bản mệnh và thân'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('MAN DOC'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.text('MAN DOC')),
    );
    expect(container.read(readerSectionKeyProvider)?.slug, 'ban_menh_va_than');
    await _unmount(tester);
  });

  testWidgets('chưa có lá số: báo chưa chọn lá số', (tester) async {
    await _pump(tester, [
      interpretationControllerProvider.overrideWith(
        () => _FakeController(_state(withChart: false)),
      ),
    ]);

    expect(find.text('Chưa chọn lá số'), findsOneWidget);
    expect(find.text('Đã mở 0 / 0 mục'), findsNothing);
    await _unmount(tester);
  });

  test('mở khoá một mục chỉ đổi trạng thái đúng thẻ đó', () async {
    final fake = _FakeController(_state());
    final container = ProviderContainer(
      overrides: [interpretationControllerProvider.overrideWith(() => fake)],
    );
    addTearDown(container.dispose);

    var aChanges = 0;
    var bChanges = 0;
    var progressChanges = 0;
    container.listen(
      readingCardStatusProvider(_overviewA),
      (_, _) => aChanges++,
    );
    container.listen(
      readingCardStatusProvider(_overviewB),
      (_, _) => bChanges++,
    );
    container.listen(readingProgressProvider, (_, _) => progressChanges++);

    expect(container.read(readingProgressProvider).opened, 0);

    // Đang gửi giao dịch cho mục B: chỉ thẻ B đổi; tiến độ chưa đổi.
    fake.set(
      _state().copyWith(
        unlockStatusBySection: {_key(_overviewB): UnlockStatus.submitting},
      ),
    );
    await container.pump();
    expect(aChanges, 0);
    expect(bChanges, 1);
    expect(progressChanges, 0);
    expect(
      container.read(readingCardStatusProvider(_overviewB)),
      UnlockStatus.submitting,
    );

    // Máy chủ xác nhận quyền đọc mục B: tiến độ tăng, thẻ A vẫn đứng yên.
    fake.set(_state(unlocked: {_overviewB}));
    await container.pump();
    expect(aChanges, 0);
    expect(progressChanges, 1);
    expect(container.read(readingProgressProvider).opened, 1);
  });

  test('gói trọn bộ: đếm mục còn khóa, cộng giá, bận khi đang gửi', () {
    final fake = _FakeController(_state(unlocked: {_overviewA}));
    final container = ProviderContainer(
      overrides: [interpretationControllerProvider.overrideWith(() => fake)],
    );
    addTearDown(container.dispose);

    final bundle = container.read(readingBundleProvider);
    expect(bundle.lockedCount, 4);
    expect(bundle.cost, 400);
    expect(bundle.busy, isFalse);

    fake.set(
      _state(
        unlocked: {_overviewA},
      ).copyWith(unlockStatusBySection: {_key(_menh): UnlockStatus.submitting}),
    );
    final busy = container.read(readingBundleProvider);
    expect(busy.lockedCount, 3, reason: 'mục đang giao dịch không tính nữa');
    expect(busy.busy, isTrue);
  });
}
