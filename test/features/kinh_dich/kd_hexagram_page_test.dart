import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kd_hexagram_store.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kinh_dich_repository.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_error.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/pages/kd_hexagram_page.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/pages/kd_result_page.dart';

import 'kd_cast_flow_fakes.dart';
import 'kd_fixtures.dart';
import 'kd_memory_store.dart';

late FakeKdRepo _repo;
late MemoryKdHexagramStore _store;
late GoRouter _router;

Future<void> _pump(
  WidgetTester tester, {
  int id = 14,
  void Function(FakeKdRepo repo, MemoryKdHexagramStore store)? setup,
  Size size = const Size(390, 900),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _repo = FakeKdRepo();
  _store = MemoryKdHexagramStore();
  setup?.call(_repo, _store);
  _router = GoRouter(
    initialLocation: AppRoute.kinhDichHexagram(id),
    routes: [
      GoRoute(
        path: '/kinh-dich/hexagram/:id',
        builder: (_, s) => KdHexagramPage(
          hexagramId: int.tryParse(s.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: AppRoute.kinhDichResult,
        builder: (_, _) => const KdResultPage(),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        kinhDichRepositoryProvider.overrideWithValue(_repo),
        kdHexagramStoreProvider.overrideWithValue(_store),
      ],
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp.router(routerConfig: _router),
      ),
    ),
  );
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 200));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 200));
  await tester.tap(finder.first);
  await _settle(tester);
}

/// Trang dựng lười: cuộn cho tới khi khối cần tìm được dựng.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump(const Duration(milliseconds: 200));
}

Future<void> _toTop(WidgetTester tester) async {
  await tester.drag(find.byType(Scrollable).first, const Offset(0, 4000));
  await _settle(tester);
}

void _prime(FakeKdRepo repo, MemoryKdHexagramStore store) =>
    store.list = KdStoredHexagrams(kdLibrary().all, DateTime.now());

void main() {
  testWidgets('mở quẻ 14: đầu thẻ, sáu hào tĩnh, kinh văn, quẻ liên quan', (
    tester,
  ) async {
    await _pump(tester, setup: _prime);
    expect(find.text('Chi Tiết & Giả Lập Quẻ'), findsOneWidget);
    expect(find.textContaining('QUẺ #14 · THƯỢNG LY · HẠ CÀN'), findsOneWidget);
    expect(find.text('Hỏa Thiên Đại Hữu'), findsWidgets);
    for (var i = 1; i <= 6; i++) {
      expect(find.text('Hào $i'), findsOneWidget);
    }
    expect(find.text('Tĩnh'), findsNWidgets(6));
    expect(find.text('QUẺ TĨNH'), findsOneWidget);
    expect(find.textContaining('QUÁI TỪ'), findsOneWidget);
    expect(find.textContaining('Đại Hữu: Nguyên hanh.'), findsOneWidget);
    expect(_repo.detailCalls, [14]);
    await _unmount(tester);
  });

  testWidgets('bật hào 3: quẻ đích #38, "Hào đang bật: H3", "Bỏ hết" xóa', (
    tester,
  ) async {
    await _pump(tester, setup: _prime);
    await _tap(tester, find.text('Hào 3'));
    expect(
      find.textContaining('BIẾN THÀNH QUẺ ĐÍCH (1 HÀO ĐỘNG)'),
      findsOneWidget,
    );
    expect(find.textContaining('#38 · Hỏa Trạch Khuê'), findsOneWidget);
    expect(find.textContaining('Hào đang bật: H3'), findsOneWidget);
    expect(find.text('○ Động'), findsOneWidget);
    await _reveal(tester, find.textContaining('HÀO TỪ TIÊU ĐIỂM'));
    expect(find.textContaining('HÀO TỪ TIÊU ĐIỂM'), findsOneWidget);
    await _toTop(tester);

    await _tap(tester, find.text('Bỏ hết'));
    expect(find.text('QUẺ TĨNH'), findsOneWidget);
    expect(find.text('Bỏ hết'), findsNothing);
    expect(find.textContaining('HÀO TỪ TIÊU ĐIỂM'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('hào âm động hiện "× Động"; chạm lần nữa thì tắt', (
    tester,
  ) async {
    await _pump(tester, setup: _prime);
    await _tap(tester, find.text('Hào 5'));
    expect(find.text('× Động'), findsOneWidget);
    await _tap(tester, find.text('Hào 5'));
    expect(find.text('Tĩnh'), findsNWidgets(6));
    await _unmount(tester);
  });

  testWidgets('Kinh Văn rồi Nạp Giáp xếp nối nhau, không có tab', (
    tester,
  ) async {
    await _pump(tester, setup: _prime);
    expect(find.text('CHU HY BẢN NGHĨA'), findsOneWidget);
    expect(find.textContaining('QUÁI TỪ'), findsOneWidget);
    expect(find.text('Kinh Văn'), findsNothing);
    await _reveal(tester, find.text('BẢNG NẠP GIÁP LỤC HÀO'));
    await _reveal(tester, find.textContaining('LỤC THÂN · CAN CHI'));
    expect(find.textContaining('Quái thân'), findsOneWidget);
    expect(find.text('H6'), findsOneWidget);
    expect(find.text('H1'), findsOneWidget);
    expect(find.text('Thế'), findsOneWidget);
    expect(find.text('Ứng'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('có đủ ba quẻ liên quan, chạm Hỗ mở quẻ đó', (tester) async {
    await _pump(tester, setup: _prime);
    final detail = (await tester.runAsync(() => _repo.hexagram(14)))!;
    await _reveal(tester, find.text('QUẺ LIÊN QUAN'));
    expect(find.text('HỖ'), findsOneWidget);
    expect(find.text('THÁC'), findsOneWidget);
    expect(find.text('TÔNG'), findsOneWidget);
    final hoId = detail.related.ho!;
    await _tap(tester, find.textContaining('#$hoId · '));
    expect(
      _router.state.uri.path,
      AppRoute.kinhDichHexagram(hoId),
      reason: 'mở đúng quẻ Hỗ',
    );
    await _unmount(tester);
  });

  testWidgets('"Lập lá quẻ" gửi đúng một lệnh cast với 6 hào và mở lá quẻ', (
    tester,
  ) async {
    await _pump(tester, setup: _prime);
    await _tap(tester, find.text('Hào 3'));
    await _tap(tester, find.text('LẬP LÁ QUẺ TỪ CẤU HÌNH NÀY'));
    expect(_repo.castRequests, hasLength(1));
    final request = _repo.castRequests.single;
    expect(request.lines, [7, 7, 9, 7, 8, 7]);
    expect(find.text('Lá Quẻ & Luận Giải'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('bấm đúp lúc đang lập quẻ vẫn chỉ một lệnh, nút báo đang chạy', (
    tester,
  ) async {
    final gate = Completer<void>();
    await _pump(
      tester,
      setup: (repo, store) {
        _prime(repo, store);
        repo.castGate = gate.future;
      },
    );
    final button = find.text('LẬP LÁ QUẺ TỪ CẤU HÌNH NÀY');
    await tester.ensureVisible(button);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(button);
    await tester.pump();
    expect(find.text('ĐANG LẬP QUẺ…'), findsOneWidget);
    await tester.tap(find.text('ĐANG LẬP QUẺ…'), warnIfMissed: false);
    await tester.pump();
    gate.complete();
    await _settle(tester);
    expect(_repo.castRequests, hasLength(1));
    await _unmount(tester);
  });

  testWidgets('lập quẻ lỗi: báo lỗi, ở lại trang, thử lại được', (
    tester,
  ) async {
    await _pump(
      tester,
      setup: (repo, store) {
        _prime(repo, store);
        repo.castError = KdException.of(KdErrorKind.offline);
      },
    );
    await _tap(tester, find.text('LẬP LÁ QUẺ TỪ CẤU HÌNH NÀY'));
    expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
    expect(find.text('Lá Quẻ & Luận Giải'), findsNothing);
    _repo.castError = null;
    await tester.pump(const Duration(seconds: 6));
    await _tap(tester, find.text('LẬP LÁ QUẺ TỪ CẤU HÌNH NÀY'));
    expect(find.text('Lá Quẻ & Luận Giải'), findsOneWidget);
    expect(_repo.castRequests, hasLength(2));
    await _unmount(tester);
  });

  testWidgets('mất mạng nhưng quẻ đã lưu máy: vẫn xem được, không gọi mạng', (
    tester,
  ) async {
    await _pump(
      tester,
      setup: (repo, store) {
        _prime(repo, store);
        repo.detailError = KdException.of(KdErrorKind.offline);
        store.details[14] = Map<String, dynamic>.from(
          kdFixture('hexagram_14')['data'] as Map,
        );
      },
    );
    expect(find.textContaining('QUẺ #14 · THƯỢNG LY · HẠ CÀN'), findsOneWidget);
    expect(_repo.detailCalls, isEmpty);
    await _unmount(tester);
  });

  testWidgets('tải lỗi: báo lỗi và "Thử lại" tải được', (tester) async {
    await _pump(
      tester,
      setup: (repo, store) {
        _prime(repo, store);
        repo.detailError = KdException.of(KdErrorKind.offline);
      },
    );
    expect(find.text('Chưa tải được quẻ'), findsOneWidget);
    _repo.detailError = null;
    await _tap(tester, find.text('Thử lại'));
    expect(find.textContaining('QUẺ #14 · THƯỢNG LY · HẠ CÀN'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('số quẻ không hợp lệ: báo, không gọi mạng', (tester) async {
    await _pump(tester, id: 99);
    expect(find.text('Không có quẻ này'), findsOneWidget);
    expect(_repo.detailCalls, isEmpty);
    expect(_repo.hexagramsCalls, 0);
    await _unmount(tester);
  });

  for (final width in [288.0, 320.0, 412.0]) {
    testWidgets('không tràn ở bề ngang $width, chữ lớn 1.6×', (tester) async {
      await _pump(
        tester,
        setup: _prime,
        size: Size(width, 760),
        textScale: 1.6,
      );
      expect(tester.takeException(), isNull);
      await _tap(tester, find.text('Hào 3'));
      expect(tester.takeException(), isNull);
      await _reveal(tester, find.textContaining('LỤC THÂN · CAN CHI'));
      expect(tester.takeException(), isNull);
      await _unmount(tester);
    });
  }

  testWidgets('trợ năng: chi tiết quẻ có vùng chạm và nhãn đạt chuẩn', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, setup: _prime);
    await expectAccessible(tester);
    handle.dispose();
    await _unmount(tester);
  });
}
