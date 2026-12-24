import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/core/settings/app_settings.dart';
import 'package:tuvicuatoi/core/settings/app_settings_store.dart';
import 'package:tuvicuatoi/features/interpretation/domain/interpretation_models.dart';
import 'package:tuvicuatoi/features/interpretation/domain/section_content.dart';
import 'package:tuvicuatoi/features/interpretation/presentation/controllers/interpretation_controller.dart';
import 'package:tuvicuatoi/features/interpretation/presentation/providers/reader_providers.dart';
import 'package:tuvicuatoi/features/interpretation/presentation/reading_page.dart';
import 'package:tuvicuatoi/features/interpretation/presentation/state/interpretation_state.dart';

const _chartId = 'chart-1';

ReadingSection _section(String group, String slug, String title) =>
    ReadingSection(
      id: '$group/$slug',
      groupSlug: group,
      groupTitle: group,
      sectionSlug: slug,
      title: title,
      subtitle: '',
      summary: '',
      iconName: '',
      coinCost: 100,
      order: 1,
    );

final _banMenh = _section('tong_quan_ban_menh', 'ban_menh_va_than', 'Bản mệnh');
final _amDuong = _section(
  'tong_quan_ban_menh',
  'am_duong_ngu_hanh',
  'Âm dương',
);

const _article =
    'Liêm Trinh – Phá Quân thủ cung Dậu\n\n'
    'Tài mạch của đương số mang khí tượng khai phá mạnh mẽ hiếm thấy.\n\n'
    'Xét kỹ thế đứng Tam Hợp, tài lộc sinh trưởng từ năng lực dẫn dắt.\n\n'
    'Lời khuyên ứng dụng: Phân bổ 60% tích lũy an toàn.';

InterpretationState _state({
  bool unlocked = true,
  InterpretationMode mode = InterpretationMode.deep,
}) => InterpretationState(
  context: const InterpretationChartContext(
    name: 'Lá số thử',
    chartId: _chartId,
    chartData: {
      'palaces': {
        'a': {
          'id': 'a',
          'name': 'MỆNH',
          'mainStars': [
            {'name': 'Vũ Khúc', 'tag': '(M)'},
          ],
        },
      },
    },
  ),
  mode: mode,
  sections: [_banMenh, _amDuong],
  catalog: const ReadingCatalog(
    sections: [],
    pricing: ReadingPricing(buyOneGetBothModes: true),
  ),
  canonicalUnlockedKeys: unlocked
      ? {
          ReadingSectionKey(
            chartId: _chartId,
            mode: mode,
            groupSlug: _banMenh.groupSlug,
            sectionSlug: _banMenh.sectionSlug,
          ),
        }
      : const {},
  contentByMode: {
    mode: const InterpretationData(
      personalityCore: _article,
      fieldSources: {'personalityCore': ContentSource.savedInterpretation},
    ),
  },
);

class _Fake extends InterpretationController {
  _Fake(this.initial);
  final InterpretationState initial;
  InterpretationMode? changedTo;

  @override
  InterpretationState build() => initial;

  @override
  void changeMode(InterpretationMode mode) {
    // Không gọi super: bản thật sẽ tải bài qua mạng.
    changedTo = mode;
  }
}

class _MemoryStore implements AppSettingsStore {
  final data = <String, String>{};
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required _Fake fake,
  _MemoryStore? store,
  ReadingSection? open,
  List<Override> extra = const [],
  double height = 800,
}) async {
  tester.view.physicalSize = Size(362 * 2, height * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => const ReadingPage())],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        interpretationControllerProvider.overrideWith(() => fake),
        appSettingsStoreProvider.overrideWithValue(store ?? _MemoryStore()),
        ...extra,
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(ReadingPage)),
  );
  if (open != null) {
    container.read(readerSectionKeyProvider.notifier).open(open);
  }
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
  return container;
}

Future<void> _unmount(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox());

void main() {
  testWidgets(
    'đã mở khóa: hiện tiêu đề lớn, thân bài, hộp lời khuyên, thời gian đọc',
    (tester) async {
      await _pump(tester, fake: _Fake(_state()), open: _banMenh);

      expect(find.text('Bản mệnh'), findsWidgets);
      expect(find.text('Liêm Trinh – Phá Quân thủ cung Dậu'), findsOneWidget);
      expect(find.textContaining('Tài mạch của đương số'), findsOneWidget);
      expect(find.text('LỜI KHUYÊN ỨNG DỤNG'), findsOneWidget);
      expect(find.text('Phân bổ 60% tích lũy an toàn.'), findsOneWidget);
      expect(find.text('1 phút đọc'), findsOneWidget);
      expect(find.text('TỔNG QUAN BẢN MỆNH'), findsOneWidget);
      expect(find.text('Hỏi AI mục này →'), findsOneWidget);
      expect(find.text('Mở khóa 100 Xu để đọc tiếp'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets('chưa mở khóa: chỉ có đoạn xem trước và nút mở khóa', (
    tester,
  ) async {
    await _pump(tester, fake: _Fake(_state(unlocked: false)), open: _banMenh);

    expect(find.text('Mở khóa 100 Xu để đọc tiếp'), findsOneWidget);
    expect(
      find.text('Mua 1 mục đọc được cả Bản Tinh Gọn và Bản Chuyên Sâu.'),
      findsOneWidget,
    );
    expect(find.text('Hỏi AI mục này →'), findsNothing);
    expect(find.text('LỜI KHUYÊN ỨNG DỤNG'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('công tắc chế độ gọi đổi chế độ đọc', (tester) async {
    final fake = _Fake(_state());
    await _pump(tester, fake: fake, open: _banMenh);

    await tester.tap(find.text('Bản Tinh Gọn'));
    await tester.pump();
    expect(fake.changedTo, InterpretationMode.everyday);
    await _unmount(tester);
  });

  testWidgets('Mục tiếp theo đổi sang mục kế và mục đầu không có Mục trước', (
    tester,
  ) async {
    final container = await _pump(
      tester,
      fake: _Fake(_state()),
      open: _banMenh,
    );
    expect(find.text('Mục trước'), findsNothing);
    expect(find.text('Mục tiếp theo'), findsOneWidget);

    await tester.ensureVisible(find.text('Mục tiếp theo'));
    await tester.pump();
    await tester.tap(find.text('Mục tiếp theo'));
    await tester.pump(const Duration(milliseconds: 100));

    expect(container.read(readerSectionKeyProvider)?.slug, 'am_duong_ngu_hanh');
    expect(find.text('Âm dương'), findsWidgets);
    expect(find.text('Mục trước'), findsOneWidget);
    expect(find.text('Mục tiếp theo'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('sheet Aa: đổi cỡ chữ và nền Đêm, được lưu xuống kho', (
    tester,
  ) async {
    final store = _MemoryStore();
    await _pump(tester, fake: _Fake(_state()), store: store, open: _banMenh);
    expect(find.text('Aa Giấy'), findsOneWidget);

    await tester.tap(find.text('Aa Giấy'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Tùy Chỉnh Đọc'), findsOneWidget);
    expect(find.text('CỠ CHỮ · 16px'), findsOneWidget);

    await tester.tap(find.text('A+'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('CỠ CHỮ · 17px'), findsOneWidget);
    expect(store.data[AppSettingsKeys.readerFontSize], '17');

    await tester.tap(find.text('Đêm Sepia'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(store.data[AppSettingsKeys.readerNight], 'true');
    expect(find.text('Aa Đêm'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('cuộn xuống ẩn thanh công cụ, cuộn lên hiện lại', (tester) async {
    await _pump(tester, fake: _Fake(_state()), open: _banMenh, height: 260);
    final slide = find.byType(AnimatedSlide);
    expect(tester.widget<AnimatedSlide>(slide).offset, Offset.zero);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pump(const Duration(milliseconds: 300));
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    expect(position.pixels, greaterThan(80), reason: 'phải cuộn được');
    expect(tester.widget<AnimatedSlide>(slide).offset, const Offset(0, -1));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 200));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<AnimatedSlide>(slide).offset, Offset.zero);
    await _unmount(tester);
  });

  testWidgets('mở theo mã mục (từ Thiên Bàn) vẫn khớp đúng mục', (
    tester,
  ) async {
    final container = await _pump(tester, fake: _Fake(_state()));
    container
        .read(readerSectionKeyProvider.notifier)
        .openSlug('ban_menh_va_than');
    await tester.pump();

    expect(find.textContaining('Tài mạch của đương số'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('danh mục đang tải: hiện đang tải, không báo không tìm thấy', (
    tester,
  ) async {
    final loading = _state().copyWith(
      sections: const [],
      isLoadingSections: true,
    );
    final container = await _pump(tester, fake: _Fake(loading));
    container
        .read(readerSectionKeyProvider.notifier)
        .openSlug('ban_menh_va_than');
    await tester.pump();

    expect(find.text('Đang tải luận giải…'), findsOneWidget);
    expect(find.text('Không tìm thấy mục luận giải'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('chưa chọn mục: báo không tìm thấy', (tester) async {
    await _pump(tester, fake: _Fake(_state()));
    expect(find.text('Không tìm thấy mục luận giải'), findsOneWidget);
    await _unmount(tester);
  });
}
