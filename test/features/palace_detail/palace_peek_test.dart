import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/ai_chat/presentation/state/ai_chat_launcher_suppression.dart';
import 'package:tuvicuatoi/features/horoscope/domain/chart_result.dart';
import 'package:tuvicuatoi/features/palace_detail/data/palace_detail_repository.dart';
import 'package:tuvicuatoi/features/palace_detail/domain/palace_detail_models.dart';
import 'package:tuvicuatoi/features/palace_detail/domain/palace_peek.dart';
import 'package:tuvicuatoi/features/palace_detail/presentation/palace_peek_sheet.dart';

const _branches = [
  'Tý', 'Sửu', 'Dần', 'Mão', 'Thìn', 'Tỵ', //
  'Ngọ', 'Mùi', 'Thân', 'Dậu', 'Tuất', 'Hợi',
];

// Tên cung theo địa chi, đúng lá số mẫu trong bản thiết kế.
const _names = {
  'Tý': 'PHỤ MẪU',
  'Sửu': 'MỆNH',
  'Dần': 'HUYNH ĐỆ',
  'Mão': 'PHÚC ĐỨC',
  'Thìn': 'ĐIỀN TRẠCH',
  'Tỵ': 'QUAN LỘC',
  'Ngọ': 'NÔ BỘC',
  'Mùi': 'THIÊN DI',
  'Thân': 'TẬT ÁCH',
  'Dậu': 'TÀI BẠCH',
  'Tuất': 'TỬ TỨC',
  'Hợi': 'PHU THÊ',
};

ChartResult _chart({bool full = true}) => ChartResult.fromJson({
  'namXem': '2026 (Bính Ngọ) • 23 tuổi',
  'palaces': {
    for (final branch in _branches)
      branch: {
        'id': branch,
        'branch': branch,
        'canChi': branch == 'Dậu' ? 'Quý Dậu' : 'Giáp $branch',
        'name': _names[branch],
        'element': 'Kim',
        'vongTrangSinh': branch == 'Dậu' ? 'Mộc Dục' : 'Tuyệt',
        'daiHanAge': branch == 'Dậu' && full ? 82 : null,
        'thangHan': branch == 'Dậu' && full ? 'T1' : '',
        'tieuHanAges': branch == 'Dậu' && full ? [12, 24, 36] : <int>[],
        'mainStars': branch == 'Dậu'
            ? [
                {'name': 'Liêm Trinh', 'tag': '(H)'},
                {'name': 'Phá Quân', 'tag': '(H)'},
              ]
            : <Map<String, dynamic>>[],
        'luckyStars': branch == 'Dậu' ? ['Bát Tọa', 'Ân Quang'] : <String>[],
        'badStars': branch == 'Dậu' && full ? ['Thiên Không'] : <String>[],
      },
  },
});

ChartPalace _palace(ChartResult chart, String branch) =>
    chart.palaces.firstWhere((p) => p.branch == branch);

class _FakeRepository extends PalaceDetailRepository {
  _FakeRepository(this.rules) : super(Dio());

  final List<PalaceRule> rules;
  int calls = 0;

  @override
  Future<List<PalaceRule>> getPalaceRules({
    required String palaceName,
    required List<String> stars,
    CancelToken? cancelToken,
  }) async {
    calls++;
    return rules;
  }
}

void main() {
  group('PalacePeek', () {
    test('khớp bản thiết kế: tam hợp, xung chiếu, nhị hợp và các dòng hạn', () {
      final chart = _chart();
      final peek = PalacePeek.of(chart, _palace(chart, 'Dậu'));

      expect(peek.title, 'Soi cung TÀI BẠCH');
      expect(peek.subtitle, 'THIÊN BÀN LƯU NIÊN 2026');
      expect(peek.heading, 'TÀI BẠCH · Quý Dậu · Kim');
      expect(peek.facts, [
        'Đại hạn 82–91 tuổi · Mộc Dục',
        'Tháng hạn · T1',
        'Tuổi tiểu hạn · 12, 24, 36',
      ]);
      expect(peek.stars, const [
        PeekRow('Chính tinh', 'Liêm Trinh (H), Phá Quân (H)'),
        PeekRow('Cát tinh', 'Bát Tọa, Ân Quang'),
        PeekRow('Hung tinh', 'Thiên Không'),
      ]);
      expect(peek.relations, const [
        PeekRow('Tam hợp', 'QUAN LỘC và MỆNH', bold: false),
        PeekRow('Xung chiếu', 'PHÚC ĐỨC', bold: false),
        PeekRow('Nhị hợp', 'ĐIỀN TRẠCH', bold: false),
      ]);
    });

    test('thiếu dữ liệu thì bỏ dòng, không bịa', () {
      final chart = _chart(full: false);
      final peek = PalacePeek.of(chart, _palace(chart, 'Dậu'));
      expect(peek.facts, ['Tràng Sinh · Mộc Dục']);
      expect(peek.stars.map((r) => r.label), ['Chính tinh', 'Cát tinh']);
    });

    test('cung không có chính tinh ghi Vô Chính Diệu', () {
      final chart = _chart();
      final peek = PalacePeek.of(chart, _palace(chart, 'Tý'));
      expect(peek.stars.single, const PeekRow('Chính tinh', 'Vô Chính Diệu'));
    });

    test('nhị hợp đúng cho cả 12 chi (lục hợp)', () {
      final chart = _chart();
      const pairs = {
        'Tý': 'Sửu', 'Dần': 'Hợi', 'Mão': 'Tuất', //
        'Thìn': 'Dậu', 'Tỵ': 'Thân', 'Ngọ': 'Mùi',
      };
      for (final entry in pairs.entries) {
        final a = PalacePeek.of(chart, _palace(chart, entry.key));
        final b = PalacePeek.of(chart, _palace(chart, entry.value));
        expect(
          a.relations.last.value,
          _names[entry.value],
          reason: '${entry.key} ↔ ${entry.value}',
        );
        expect(b.relations.last.value, _names[entry.key]);
      }
    });
  });

  group('showPalacePeekSheet', () {
    Future<(ProviderContainer, _FakeRepository)> pumpSheet(
      WidgetTester tester, {
      required VoidCallback onRead,
      double height = 800,
    }) async {
      tester.view.physicalSize = Size(362 * 2, height * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final repository = _FakeRepository(const [
        PalaceRule(
          id: '1',
          name: 'Liêm Trinh (H) tại TÀI BẠCH',
          palace: 'TÀI BẠCH',
          stars: ['Liêm Trinh'],
          summary: 'Liêm Trinh là Đào Hoa Tinh kiêm Tù Tinh.',
          content: '',
        ),
      ]);
      final chart = _chart();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            palaceDetailRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => showPalacePeekSheet(
                      context,
                      detail: PalaceDetailContext(
                        chart: chart,
                        palace: _palace(chart, 'Dậu'),
                      ),
                      onRead: onRead,
                    ),
                    child: const Text('mở'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('mở'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      return (
        ProviderScope.containerOf(tester.element(find.byType(Scaffold).first)),
        repository,
      );
    }

    testWidgets('hiện thông tin cung và luận giải chính tinh', (tester) async {
      final (_, repository) = await pumpSheet(tester, onRead: () {});

      expect(find.text('Soi cung TÀI BẠCH'), findsOneWidget);
      expect(find.text('THIÊN BÀN LƯU NIÊN 2026'), findsOneWidget);
      expect(find.text('TÀI BẠCH · Quý Dậu · Kim'), findsOneWidget);
      expect(find.textContaining('Đại hạn 82–91 tuổi'), findsOneWidget);
      expect(find.textContaining('QUAN LỘC và MỆNH'), findsOneWidget);
      expect(
        find.textContaining('Liêm Trinh là Đào Hoa Tinh', findRichText: true),
        findsOneWidget,
      );
      expect(repository.calls, 1);
      // Ngăn giữa: hạn / sao / quan hệ cung / luận giải chính tinh.
      expect(find.byType(Divider), findsNWidgets(3));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('mở bảng thì ẩn nút AI nổi, đóng bảng thì trả lại', (
      tester,
    ) async {
      final (container, _) = await pumpSheet(tester, onRead: () {});
      expect(container.read(aiChatLauncherSuppressionProvider), 1);

      await tester.tap(find.text('Đóng'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(container.read(aiChatLauncherSuppressionProvider), 0);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('"Đọc luận giải cung này" đóng bảng rồi mới gọi onRead', (
      tester,
    ) async {
      var reads = 0;
      final (container, _) = await pumpSheet(tester, onRead: () => reads++);

      await tester.tap(find.text('Đọc luận giải cung này'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(reads, 1);
      expect(find.text('Soi cung TÀI BẠCH'), findsNothing);
      expect(container.read(aiChatLauncherSuppressionProvider), 0);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('màn thấp: nội dung cuộn được, nút đọc vẫn thấy', (
      tester,
    ) async {
      await pumpSheet(tester, onRead: () {}, height: 420);
      expect(tester.takeException(), isNull);
      expect(find.text('Đọc luận giải cung này'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
