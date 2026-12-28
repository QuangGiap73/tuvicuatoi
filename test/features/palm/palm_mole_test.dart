import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/core/network/v1_session.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/palm/data/palm_repository.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_analysis.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_enums.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_error.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_mole.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_reading.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_scan.dart';
import 'package:tuvicuatoi/features/palm/presentation/pages/palm_mole_page.dart';
import 'package:tuvicuatoi/features/palm/presentation/pages/palm_mole_result_page.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_mole_provider.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_result_provider.dart';
import 'package:tuvicuatoi/features/palm/presentation/widgets/mole/palm_mole_canvas.dart';
import 'package:tuvicuatoi/features/palm/presentation/widgets/mole/palm_mole_item_card.dart';
import 'package:tuvicuatoi/features/palm/state/palm_mole_state.dart';

import 'palm_fakes.dart';

const _id = 'scan-1';

/// Bộ HttpClient giả: mọi ảnh mạng đều trả một ảnh PNG hợp lệ, để ảnh tải được
/// trong test (mặc định test trả lỗi 400 cho mọi ảnh).
class _PngOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client();
}

class _Client implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _Request();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Request implements HttpClientRequest {
  @override
  final HttpHeaders headers = _Headers();

  @override
  Future<HttpClientResponse> close() async => _Response();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Headers implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Response extends Stream<List<int>> implements HttpClientResponse {
  static final _png = palmTestPng(8, 8);

  @override
  int get statusCode => 200;

  @override
  int get contentLength => _png.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream.value(_png).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  group('mô hình', () {
    test('PalmMolePin.toJson đúng khóa của máy chủ', () {
      const pin = PalmMolePin(
        id: 'mole_1',
        x: .123456,
        y: .5,
        tone: PalmMoleTone.redSon,
        elevation: PalmMoleElevation.raised,
        size: PalmMoleSize.prominent,
        hidden: PalmMoleHidden.yes,
      );
      final json = pin.toJson(hand: PalmHand.left);
      expect(json, {
        'mole_id': 'mole_1',
        'x': .1235,
        'y': .5,
        'tone': 'red_son',
        'elevation': 'raised',
        'size': 'PROMINENT',
        'fist_hidden': 'yes',
        'surface': 'palmar',
        'image_space': 'roi',
        'hand_side': 'LEFT',
      });
      expect(pin.toJson().containsKey('hand_side'), isFalse);
    });

    test('giá trị lạ rơi về mặc định, không làm hỏng', () {
      expect(PalmMoleTone.parse('lạ'), PalmMoleTone.blackGlossy);
      expect(PalmMoleSize.parse('large'), PalmMoleSize.medium);
      expect(PalmMoleHidden.parse(null), PalmMoleHidden.unknown);
      expect(PalmMoleElevation.parse('raised'), PalmMoleElevation.raised);
    });

    test('PalmMoleAnalysis.tryParse: trống là null, có nốt thì đọc đủ', () {
      expect(PalmMoleAnalysis.tryParse(null), isNull);
      expect(PalmMoleAnalysis.tryParse({'items': []}), isNull);
      final a = palmMoleAnalysis([
        const PalmMolePin(id: 'mole_1', x: .3, y: .4),
      ], locked: true);
      expect(a.items.single.zoneName, 'Gò số 1');
      expect(a.items.single.isLocked, isTrue);
      expect(a.items.single.hasDetail, isFalse);
      expect(a.hasLocked, isTrue);
      expect(a.handSide, PalmHand.left);
    });

    test('dựng lại ghim từ kết quả đã lưu', () {
      final a = palmMoleAnalysis([
        const PalmMolePin(
          id: 'mole_7',
          x: 1.4,
          y: .2,
          tone: PalmMoleTone.brownLight,
        ),
      ]);
      final pin = PalmMolePin.fromItem(a.items.single);
      expect(pin.id, 'mole_7');
      expect(pin.x, 1.0); // bị giới hạn trong khung
      expect(pin.tone, PalmMoleTone.brownLight);
    });

    test('tên vùng dài của máy chủ tách thành tên và phần giải thích', () {
      PalmMoleItem item(String zone) => PalmMoleAnalysis.tryParse({
        'items': [
          {'mole_id': 'm', 'zone_name': zone},
        ],
      })!.items.single;
      final long = item(
        'Gò Thủy Tinh (phần thịt ngay dưới gốc ngón út, cạnh bàn tay)',
      );
      expect(long.zoneTitle, 'Gò Thủy Tinh');
      expect(long.zoneDetail, 'phần thịt ngay dưới gốc ngón út, cạnh bàn tay');
      final cut = item('Gò Kim Tinh (không đóng ngoặc');
      expect(cut.zoneTitle, 'Gò Kim Tinh');
      expect(cut.zoneDetail, 'không đóng ngoặc');
      final plain = item('Minh Đường');
      expect(plain.zoneTitle, 'Minh Đường');
      expect(plain.zoneDetail, isEmpty);
    });

    test('nhãn mức tốt/xấu', () {
      expect(palmMoleTierOf('cat'), PalmMoleTier.good);
      expect(palmMoleTierOf('Cần lưu ý'), PalmMoleTier.caution);
      expect(palmMoleTierOf(''), PalmMoleTier.neutral);
      expect(palmMoleTierOf('???'), PalmMoleTier.neutral);
    });

    test('luận giải đã lưu nằm trong PalmReading.moleAnalysis', () {
      final json = palmFixture('interpret_locked_sample');
      expect(PalmReading.fromJson(json).moleAnalysis, isNull);
      json['mole_analysis'] = {
        'hand_side': 'LEFT',
        'items': [
          {'mole_id': 'mole_1', 'x': .5, 'y': .5, 'zone_name': 'Gò A'},
        ],
      };
      final reading = PalmReading.fromJson(json);
      expect(reading.moleAnalysis?.items.single.zoneName, 'Gò A');
    });
  });

  group('repository', () {
    (DioAdapter, PalmRepository) make() {
      final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
      final adapter = DioAdapter(dio: dio);
      adapter.onPost(
        '/auth/refresh/',
        (s) => s.reply(200, {'access_token': 'j'}),
      );
      return (adapter, PalmRepository(dio, V1Session(dio)));
    }

    test('analyzeMoles gửi các nốt kèm tay và giới tính', () async {
      final (adapter, repository) = make();
      adapter.onPost(
        '/v1/palm/moles/analyze',
        (s) => s.reply(200, {
          'success': true,
          'scan_id': 's1',
          'mole_analysis': jsonDecode(
            jsonEncode({
              'hand_side': 'LEFT',
              'items': [
                {'mole_id': 'mole_1', 'x': .2, 'y': .3},
              ],
            }),
          ),
        }),
        data: {
          'scan_id': 's1',
          'moles': [
            const PalmMolePin(
              id: 'mole_1',
              x: .2,
              y: .3,
            ).toJson(hand: PalmHand.left),
          ],
          'hand_scanned': 'LEFT',
          'gender': 'MALE',
          'locale': 'vi',
        },
      );
      final analysis = await repository.analyzeMoles(
        's1',
        const [PalmMolePin(id: 'mole_1', x: .2, y: .3)],
        hand: PalmHand.left,
        gender: PalmGender.male,
      );
      expect(analysis.items, hasLength(1));
    });

    test('phản hồi không có nốt nào: báo lỗi máy chủ', () async {
      final (adapter, repository) = make();
      adapter.onPost(
        '/v1/palm/moles/analyze',
        (s) => s.reply(200, {'success': true, 'mole_analysis': {}}),
        data: Matchers.any,
      );
      await expectLater(
        repository.analyzeMoles('s1', const [
          PalmMolePin(id: 'mole_1', x: .2, y: .3),
        ]),
        throwsA(
          isA<PalmException>().having(
            (e) => e.kind,
            'kind',
            PalmErrorKind.server,
          ),
        ),
      );
    });

    test('clearMoles gọi DELETE đúng đường dẫn', () async {
      final (adapter, repository) = make();
      adapter.onDelete(
        '/v1/palm/moles/s1',
        (s) => s.reply(200, {'success': true, 'cleared': true}),
      );
      await repository.clearMoles('s1');
    });
  });

  group('PalmMoleController', () {
    late FakePalmRepository repo;
    late ProviderContainer container;

    PalmMoleController ctl() => container.read(palmMoleProvider(_id).notifier);
    PalmMoleState st() => container.read(palmMoleProvider(_id));

    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    }

    Future<void> start() async {
      repo = FakePalmRepository();
      container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
          palmRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authControllerProvider.future);
      // Giữ kết quả lần quét sống như khi màn hình đang mở.
      container.listen(palmResultProvider(_id), (_, _) {});
      await container.read(palmResultProvider(_id).future);
      container.listen(palmMoleProvider(_id), (_, _) {});
    }

    test(
      'thêm nốt: chọn nốt mới, đánh số theo thứ tự, giới hạn trong khung',
      () async {
        await start();
        final a = ctl().addPin(.3, .4)!;
        final b = ctl().addPin(1.5, -.2)!;
        expect(st().pins.length, 2);
        expect(st().numberOf(a), 1);
        expect(st().numberOf(b), 2);
        expect(st().selectedId, b);
        expect(st().pinById(b)!.x, 1.0);
        expect(st().pinById(b)!.y, 0.0);
      },
    );

    test('đủ $palmMaxMoles nốt thì không thêm nữa', () async {
      await start();
      for (var i = 0; i < palmMaxMoles; i++) {
        expect(ctl().addPin(.1 * i, .5), isNotNull);
      }
      expect(st().isFull, isTrue);
      expect(ctl().addPin(.5, .5), isNull);
      expect(st().pins.length, palmMaxMoles);
    });

    test('updatePin ghi nhiều đặc điểm trong một lần', () async {
      await start();
      final a = ctl().addPin(.2, .2)!;
      var changes = 0;
      container.listen(palmMoleProvider(_id), (_, _) => changes++);
      ctl().updatePin(a, tone: PalmMoleTone.redSon, size: PalmMoleSize.medium);
      expect(changes, 1);
      expect(st().pinById(a)!.summary, 'Đỏ son · Phẳng · Vừa');
    });

    test('sửa đặc điểm, dời, xoá và đánh số lại; mã không trùng lại', () async {
      await start();
      final a = ctl().addPin(.2, .2)!;
      final b = ctl().addPin(.6, .6)!;
      ctl().setTone(a, PalmMoleTone.redSon);
      ctl().setElevation(a, PalmMoleElevation.raised);
      ctl().setSize(a, PalmMoleSize.prominent);
      ctl().setHidden(a, PalmMoleHidden.no);
      ctl().movePin(a, .25, .35);
      final pin = st().pinById(a)!;
      expect(pin.summary, 'Đỏ son · Nổi lồi · Nổi bật');
      expect(pin.hidden, PalmMoleHidden.no);
      expect((pin.x, pin.y), (.25, .35));
      ctl().removePin(a);
      expect(st().numberOf(b), 1);
      final c = ctl().addPin(.5, .5)!;
      expect(c, isNot(a));
      expect(c, isNot(b));
    });

    test('phân tích: gửi tay + giới tính, có kết quả, báo done', () async {
      await start();
      ctl().addPin(.3, .3);
      ctl().addPin(.6, .5);
      final phases = <PalmMolePhase>[];
      container.listen(palmMoleProvider(_id), (_, n) => phases.add(n.phase));
      expect(await ctl().analyze(), isTrue);
      expect(repo.moleCalls.single, (2, PalmHand.left, PalmGender.male));
      expect(st().analysis!.items.length, 2);
      expect(st().phase, PalmMolePhase.done);
      expect(st().changedSinceAnalysis, isFalse);
      expect(phases, [PalmMolePhase.analyzing, PalmMolePhase.done]);
      ctl().acknowledgeDone();
      expect(st().phase, PalmMolePhase.editing);
      // Sửa ghim sau khi phân tích: đánh dấu cần phân tích lại.
      ctl().movePin(st().pins.first.id, .1, .1);
      expect(st().changedSinceAnalysis, isTrue);
    });

    test(
      'không có nốt thì không gửi; đang phân tích thì không gửi lần hai',
      () async {
        await start();
        expect(await ctl().analyze(), isFalse);
        expect(repo.moleCalls, isEmpty);
        ctl().addPin(.3, .3);
        final hold = repo.holds['moles'] = Completer<void>();
        final first = ctl().analyze();
        await settle();
        expect(st().isAnalyzing, isTrue);
        expect(await ctl().analyze(), isFalse);
        // Đang phân tích: không sửa được ghim.
        expect(ctl().addPin(.5, .5), isNull);
        hold.complete();
        expect(await first, isTrue);
        expect(repo.moleCalls.length, 1);
      },
    );

    test('lỗi mạng: giữ nguyên ghim, báo lỗi, thử lại được', () async {
      await start();
      ctl().addPin(.3, .3);
      repo.failures['moles'] = [PalmException.of(PalmErrorKind.offline)];
      expect(await ctl().analyze(), isFalse);
      expect(st().phase, PalmMolePhase.error);
      expect(st().message, PalmException.of(PalmErrorKind.offline).message);
      expect(st().pins.length, 1);
      expect(await ctl().analyze(), isTrue);
      expect(st().phase, PalmMolePhase.done);
    });

    test('xoá: chưa có kết quả thì không gọi máy chủ; có thì gọi', () async {
      await start();
      ctl().addPin(.3, .3);
      expect(await ctl().clear(), isTrue);
      expect(repo.moleClears, 0);
      expect(st().pins, isEmpty);
      ctl().addPin(.3, .3);
      await ctl().analyze();
      expect(await ctl().clear(), isTrue);
      expect(repo.moleClears, 1);
      expect(st().analysis, isNull);
      expect(st().pins, isEmpty);
    });

    test('xoá lỗi: giữ nguyên kết quả và báo lỗi', () async {
      await start();
      ctl().addPin(.3, .3);
      await ctl().analyze();
      repo.failures['clearMoles'] = [PalmException.of(PalmErrorKind.offline)];
      expect(await ctl().clear(), isFalse);
      expect(st().analysis, isNotNull);
      expect(st().phase, PalmMolePhase.error);
    });

    test('mở lại lần quét đã có luận giải nốt ruồi: dựng lại ghim', () async {
      repo = FakePalmRepository();
      final json = palmFixture('interpret_locked_sample');
      json['mole_analysis'] = {
        'hand_side': 'LEFT',
        'items': [
          {'mole_id': 'mole_1', 'x': .2, 'y': .3, 'tone_id': 'red_son'},
          {'mole_id': 'mole_2', 'x': .6, 'y': .7, 'tone_id': 'brown_dark'},
        ],
      };
      repo.unlockedScans.clear();
      repo.detail = PalmScanDetail(
        summary: palmSummary(_id),
        analysis: PalmAnalysis.fromJson(palmFixture('analyze_sample')),
        reading: PalmReading.fromJson(json),
      );
      container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
          palmRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authControllerProvider.future);
      // Giữ kết quả lần quét sống như khi màn hình đang mở.
      container.listen(palmResultProvider(_id), (_, _) {});
      await container.read(palmResultProvider(_id).future);
      container.listen(palmMoleProvider(_id), (_, _) {});
      expect(st().pins.length, 2);
      expect(st().pins.first.tone, PalmMoleTone.redSon);
      expect(st().analysis, isNotNull);
      expect(st().changedSinceAnalysis, isFalse);
      expect(ctl().addPin(.5, .5), 'mole_3');
    });
  });

  group('thẻ luận giải', () {
    testWidgets('chữ dài từ máy chủ không làm vỡ bố cục ở màn hẹp', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(640, 1400);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.runAsync(HeritageArt.preload);
      final item = PalmMoleAnalysis.tryParse({
        'items': [
          {
            'mole_id': 'm1',
            'zone_name':
                'Gò Thủy Tinh (phần thịt ngay dưới gốc ngón út, sát cạnh bàn tay)',
            'classic_title': 'Thủy Tinh · gò trí tuệ và giao tiếp',
            'badge_label': 'Nâu đậm · Tích lũy chắc chắn & bền bỉ',
            'tone_id': 'brown_dark',
            'summary_short': 'Tóm tắt.',
          },
        ],
      })!.items.single;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: PalmMoleItemCard(number: 1, item: item),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      // Tên vùng nằm ngang, đủ rộng (không bị bóp thành cột chữ).
      expect(tester.getSize(find.text('Gò Thủy Tinh')).width, greaterThan(90));
      expect(
        find.text('Nâu đậm · Tích lũy chắc chắn & bền bỉ'),
        findsOneWidget,
      );
    });
  });

  group('màn hình', () {
    late FakePalmRepository repo;
    late ProviderContainer container;
    late GoRouter router;
    HttpOverrides? previous;

    setUp(() {
      previous = HttpOverrides.current;
      HttpOverrides.global = _PngOverrides();
    });
    tearDown(() => HttpOverrides.global = previous);

    Future<void> settleImage(WidgetTester tester) async {
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 30));
      }
    }

    Future<void> pumpPage(WidgetTester tester, {bool locked = false}) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.runAsync(HeritageArt.preload);
      repo = FakePalmRepository()..moleLocked = locked;
      container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
          palmRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);
      await tester.runAsync(
        () => container.read(authControllerProvider.future),
      );
      router = GoRouter(
        initialLocation: AppRoute.palm,
        routes: [
          GoRoute(
            path: AppRoute.palm,
            builder: (_, _) => const Scaffold(body: Text('trang đầu')),
            routes: [
              GoRoute(
                path: 'moles/:scanId',
                builder: (_, s) =>
                    PalmMolePage(scanId: s.pathParameters['scanId']!),
                routes: [
                  GoRoute(
                    path: 'result',
                    builder: (_, s) =>
                        PalmMoleResultPage(scanId: s.pathParameters['scanId']!),
                  ),
                ],
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump();
      router.push(AppRoute.palmMolesOf(_id));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await settleImage(tester);
    }

    Future<void> tapCanvas(
      WidgetTester tester, [
      Offset shift = Offset.zero,
    ]) async {
      await tester.tapAt(tester.getCenter(find.byType(PalmMoleCanvas)) + shift);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('màn trống: có hướng dẫn, nút phân tích bị khóa', (
      tester,
    ) async {
      await pumpPage(tester);
      expect(find.text('Chấm Nốt Ruồi'), findsOneWidget);
      expect(find.textContaining('Chưa có nốt ruồi nào'), findsOneWidget);
      final button = find.text('PHÂN TÍCH NỐT RUỒI');
      expect(button, findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('chạm ảnh đặt nốt và mở bảng chỉnh; chọn màu áp ngay', (
      tester,
    ) async {
      await pumpPage(tester);
      await tapCanvas(tester);
      expect(container.read(palmMoleProvider(_id)).pins.length, 1);
      expect(find.text('Nốt Ruồi Số 1'), findsOneWidget);
      await tester.tap(find.text('Đỏ son'));
      await tester.pump();
      await tester.tap(find.text('Nổi lồi'));
      await tester.pump();
      await tester.tap(find.text('LƯU NỐT RUỒI'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Nốt Ruồi Số 1'), findsNothing);
      expect(find.text('Đỏ son · Nổi lồi · Nhỏ'), findsOneWidget);
      expect(find.text('PHÂN TÍCH 1 NỐT RUỒI'), findsOneWidget);
    });

    testWidgets('đóng bảng không lưu: nốt vừa đặt bị gỡ', (tester) async {
      await pumpPage(tester);
      await tapCanvas(tester);
      expect(container.read(palmMoleProvider(_id)).pins.length, 1);
      await tester.tap(find.text('Đỏ son'));
      await tester.pump();
      await tester.tap(find.text('Đóng'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));
      expect(container.read(palmMoleProvider(_id)).pins, isEmpty);
    });

    testWidgets('sửa nốt đã có rồi đóng: giữ nguyên đặc điểm cũ', (
      tester,
    ) async {
      await pumpPage(tester);
      final c = container.read(palmMoleProvider(_id).notifier);
      c.addPin(.3, .3);
      await tester.pump();
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Đỏ son'));
      await tester.pump();
      await tester.tap(find.text('Đóng'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));
      final pin = container.read(palmMoleProvider(_id)).pins.single;
      expect(pin.tone, isNot(PalmMoleTone.redSon));
    });

    testWidgets('đủ nốt: báo giới hạn khi chạm thêm', (tester) async {
      await pumpPage(tester);
      final c = container.read(palmMoleProvider(_id).notifier);
      for (var i = 0; i < palmMaxMoles; i++) {
        c.addPin(.1 + .02 * i, .1);
      }
      await tester.pump();
      await tapCanvas(tester, const Offset(40, 60));
      expect(
        find.textContaining('Tối đa $palmMaxMoles nốt ruồi'),
        findsOneWidget,
      );
      expect(container.read(palmMoleProvider(_id)).pins.length, palmMaxMoles);
    });

    testWidgets('phân tích xong mở trang kết quả với từng nốt', (tester) async {
      await pumpPage(tester);
      final c = container.read(palmMoleProvider(_id).notifier);
      c.addPin(.3, .3);
      c.addPin(.6, .6);
      await tester.pump();
      await tester.tap(find.text('PHÂN TÍCH 2 NỐT RUỒI'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));
      expect(repo.moleCalls.single.$1, 2);
      expect(find.text('Nốt Ruồi Bàn Tay'), findsOneWidget);
      expect(find.text('Gò số 1'), findsOneWidget);
      expect(find.text('Gò số 2'), findsOneWidget);
      expect(find.text('Cát'), findsOneWidget);
      expect(find.text('MỞ KHÓA TRỌN BỘ'), findsNothing);
      // Về lại màn chấm: có nút xem kết quả đã lưu.
      await tester.tap(find.text('Chấm lại'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('XEM KẾT QUẢ ĐÃ LƯU'), findsOneWidget);
      expect(find.text('PHÂN TÍCH LẠI'), findsOneWidget);
    });

    testWidgets('kết quả còn khóa: hiện ổ khóa và nút mở khóa', (tester) async {
      await pumpPage(tester, locked: true);
      final c = container.read(palmMoleProvider(_id).notifier);
      c.addPin(.3, .3);
      await tester.pump();
      await tester.tap(find.text('PHÂN TÍCH 1 NỐT RUỒI'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('MỞ KHÓA TRỌN BỘ'), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline_rounded), findsWidgets);
    });

    testWidgets('chưa chấm nốt nào: thoát ngay, không hỏi', (tester) async {
      await pumpPage(tester);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Thoát mà chưa phân tích?'), findsNothing);
      expect(find.text('trang đầu'), findsOneWidget);
    });

    testWidgets('còn nốt chưa phân tích: hỏi trước khi thoát; ở lại giữ nốt', (
      tester,
    ) async {
      await pumpPage(tester);
      container.read(palmMoleProvider(_id).notifier).addPin(.3, .3);
      await tester.pump();
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Thoát mà chưa phân tích?'), findsOneWidget);
      await tester.tap(find.text('Ở lại chấm tiếp'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Chấm Nốt Ruồi'), findsOneWidget);
      expect(container.read(palmMoleProvider(_id)).pins.length, 1);
    });

    testWidgets('nút Back của hệ thống cũng hỏi; đồng ý thì thoát', (
      tester,
    ) async {
      await pumpPage(tester);
      container.read(palmMoleProvider(_id).notifier).addPin(.3, .3);
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Thoát mà chưa phân tích?'), findsOneWidget);
      await tester.tap(find.text('Thoát'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('trang đầu'), findsOneWidget);
    });

    testWidgets('lỗi phân tích: hiện lời báo và vẫn ở màn chấm', (
      tester,
    ) async {
      await pumpPage(tester);
      container.read(palmMoleProvider(_id).notifier).addPin(.3, .3);
      repo.failures['moles'] = [PalmException.of(PalmErrorKind.offline)];
      await tester.pump();
      await tester.tap(find.text('PHÂN TÍCH 1 NỐT RUỒI'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.text(PalmException.of(PalmErrorKind.offline).message),
        findsOneWidget,
      );
      expect(find.text('Chấm Nốt Ruồi'), findsOneWidget);
    });
  });
}
