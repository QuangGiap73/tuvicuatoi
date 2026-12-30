import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_result_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/result/kd_result_body.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/result/kd_ti_yong_card.dart';

import 'kd_cast_flow_fakes.dart' show expectAccessible;
import 'kd_fixtures.dart';

class _Auth extends AuthController {
  @override
  Future<AuthSession?> build() async => null;
}

KdTiYong _tiYong(String fixture) => KdCast.fromBody(kdFixture(fixture)).tiYong;

Future<void> _pump(
  WidgetTester tester, {
  String fixture = 'cast_one_moving',
  Size size = const Size(390, 900),
  double textScale = 1,
  bool body = false,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  final container = ProviderContainer(
    overrides: [authControllerProvider.overrideWith(_Auth.new)],
  );
  addTearDown(container.dispose);
  final cast = KdCast.fromBody(kdFixture(fixture));
  container.read(kdResultProvider.notifier).open(cast, question: 'Thử');
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp(
          home: Scaffold(
            body: body
                ? const KdResultBody()
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(14),
                    child: KdTiYongCard(tiYong: cast.tiYong),
                  ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  group('đọc dữ liệu Thể – Dụng từ mẫu thật', () {
    test(
      '1 hào động: Thể Ly (Hỏa, Tướng), Dụng Càn (Kim, Tù), 4 giai đoạn',
      () {
        final t = _tiYong('cast_one_moving');
        expect(t.canShow, isTrue);
        expect(t.tiTrigram?.name, 'Ly');
        expect(t.tiElement, 'Hỏa');
        expect(t.tiStrength, 'Tướng');
        expect(t.yongTrigram?.name, 'Càn');
        expect(t.yongElement, 'Kim');
        expect(t.yongStrength, 'Tù');
        expect(t.stages.map((s) => s.title), [
          'Đầu sự · Bản quái',
          'Giữa chừng · Hỗ hạ quái',
          'Giữa chừng · Hỗ thượng quái',
          'Kết cục · Biến quái',
        ]);
        final first = t.stages.first;
        expect(first.relationInfo, KdTiYongRelation.theKhacDung);
        expect(first.tone, KdFortuneTone.good);
        expect(first.targetTrigram?.name, 'Càn');
        expect(first.targetElement, 'Kim');
        expect(first.targetStrength, 'Tù');
      },
    );

    test(
      'mọi quan hệ trong mẫu đều được nhận diện, điểm quyết định sắc thái',
      () {
        for (final name in kdCastFixtures) {
          final t = _tiYong(name);
          if (!t.applicable) continue;
          for (final s in t.stages) {
            expect(s.relationInfo, isNotNull, reason: '$name ${s.key}');
            expect(s.targetTrigram, isNotNull, reason: '$name ${s.key}');
            expect(
              s.tone,
              s.score > 0
                  ? KdFortuneTone.good
                  : s.score < 0
                  ? KdFortuneTone.bad
                  : KdFortuneTone.neutral,
            );
          }
        }
        final mai = _tiYong('cast_mai_hoa_time');
        expect(mai.stages[0].relationInfo, KdTiYongRelation.theSinhDung);
        expect(mai.stages[0].tone, KdFortuneTone.bad);
        expect(mai.stages[1].relationInfo, KdTiYongRelation.dungSinhThe);
        expect(mai.stages[1].fortune, 'Đại Cát');
        expect(mai.stages[3].relationInfo, KdTiYongRelation.tyHoa);
        expect(mai.journey, 'Tiểu Hung lúc đầu, Thứ Cát lúc kết.');
      },
    );

    test('quẻ tĩnh và 6 hào động: không phân Thể – Dụng, không hiện thẻ', () {
      for (final name in ['cast_static', 'cast_all_moving']) {
        final t = _tiYong(name);
        expect(t.applicable, isFalse, reason: name);
        expect(t.canShow, isFalse, reason: name);
        expect(t.reason, isNotEmpty, reason: name);
      }
    });

    test('mã quan hệ lạ: giữ nguyên mã, không vỡ', () {
      final s = KdTiYongStage.fromJson('benStage', {
        'relation': 'MOI_LA',
        'fortune': 'Bình',
        'score': 0,
      });
      expect(s.relationInfo, isNull);
      expect(s.relation, 'MOI_LA');
      expect(s.tone, KdFortuneTone.neutral);
    });
  });

  group('thẻ Thể – Dụng', () {
    testWidgets('hiện Thể, Dụng và đủ 4 giai đoạn với kết luận', (
      tester,
    ) async {
      await _pump(tester, fixture: 'cast_mai_hoa_time');
      expect(find.text('THỂ'), findsOneWidget);
      expect(find.text('DỤNG'), findsOneWidget);
      expect(find.text('Tốn'), findsOneWidget);
      expect(find.text('Ly'), findsOneWidget);
      expect(find.text('Đầu sự · Bản quái'), findsOneWidget);
      expect(find.text('Kết cục · Biến quái'), findsOneWidget);
      expect(find.text('Đại Cát'), findsOneWidget);
      expect(find.text('Dụng sinh Thể'), findsOneWidget);
      expect(find.textContaining('Tiểu Hung lúc đầu'), findsOneWidget);
      await _unmount(tester);
    });

    for (final c in [(288.0, 1.6), (320.0, 1.3), (412.0, 1.0)]) {
      testWidgets('không tràn ở ${c.$1.toInt()}px, chữ ${c.$2}×', (
        tester,
      ) async {
        await _pump(tester, size: Size(c.$1, 800), textScale: c.$2);
        expect(tester.takeException(), isNull);
        await _unmount(tester);
      });
    }

    testWidgets('trợ năng: nhãn đọc màn hình và vùng chạm đạt chuẩn', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester);
      expect(
        find.bySemanticsLabel(RegExp(r'^THỂ: quái Ly, hành Hỏa, Tướng$')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'^Đầu sự · Bản quái\. .*Thể khắc Dụng')),
        findsOneWidget,
      );
      await expectAccessible(tester);
      handle.dispose();
      await _unmount(tester);
    });
  });

  group('tab Lời quẻ', () {
    Future<void> scrollToEnd(WidgetTester tester) async {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
      await tester.pump();
    }

    testWidgets('lá quẻ có Thể – Dụng thì hiện tiêu đề và thẻ, sau quẻ Hỗ', (
      tester,
    ) async {
      await _pump(tester, body: true);
      await scrollToEnd(tester);
      expect(find.text('THỂ · DỤNG (MAI HOA)'), findsOneWidget);
      expect(find.byType(KdTiYongCard), findsOneWidget);
      await _unmount(tester);
    });

    for (final name in ['cast_static', 'cast_all_moving']) {
      testWidgets('$name: không hiện tiêu đề Thể – Dụng', (tester) async {
        await _pump(tester, fixture: name, body: true);
        await scrollToEnd(tester);
        expect(find.text('THỂ · DỤNG (MAI HOA)'), findsNothing);
        expect(find.byType(KdTiYongCard), findsNothing);
        await _unmount(tester);
      });
    }
  });
}
