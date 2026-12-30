import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kd_hexagram_store.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kinh_dich_repository.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_error.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/pages/kd_hexagram_page.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/pages/kd_hub_page.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/widgets/library/kd_hexagram_card.dart';
import 'package:tuvicuatoi/features/kinh_dich/state/kd_hub_state.dart';

import 'kd_cast_flow_fakes.dart';
import 'kd_fixtures.dart';
import 'kd_memory_store.dart';

class _Auth extends AuthController {
  @override
  Future<AuthSession?> build() async => null;
}

late FakeKdRepo _repo;
late MemoryKdHexagramStore _store;
late GoRouter _router;

Future<void> _pump(
  WidgetTester tester, {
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
    initialLocation: AppRoute.kinhDich,
    routes: [
      GoRoute(
        path: AppRoute.kinhDich,
        builder: (_, _) => const KdHubPage(initialTab: KdHubTab.library),
        routes: [
          GoRoute(
            path: 'hexagram/:id',
            builder: (_, s) => KdHexagramPage(
              hexagramId: int.tryParse(s.pathParameters['id'] ?? '') ?? 0,
            ),
          ),
        ],
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(_Auth.new),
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

void main() {
  testWidgets('hiện số quẻ, thẻ quẻ đầu tiên và tải mạng đúng một lần', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.textContaining('Hiển thị 64 / 64 quẻ'), findsOneWidget);
    expect(find.text('#1'), findsOneWidget);
    expect(_repo.hexagramsCalls, 1);
    expect(
      _store.listWrites,
      1,
      reason: 'lưu máy để mở lần sau không cần mạng',
    );
    await _unmount(tester);
  });

  testWidgets('tìm không dấu thu gọn danh sách; xóa từ khóa thì đủ 64', (
    tester,
  ) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField), 'dai huu');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.textContaining('Hiển thị 1 / 64'), findsOneWidget);
    expect(find.text('Hỏa Thiên Đại Hữu'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '#14');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('Hỏa Thiên Đại Hữu'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.textContaining('Hiển thị 64 / 64'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('từ khóa không khớp: báo "Không tìm thấy quẻ"', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('Không tìm thấy quẻ'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('chọn một cung thì chỉ còn 8 quẻ của cung đó', (tester) async {
    await _pump(tester);
    final palace = kdLibrary().byId(14)!.palace!.name;
    final chip = find.text(palace);
    await tester.ensureVisible(chip.first);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(chip.first);
    await _settle(tester);
    expect(find.textContaining('Hiển thị 8 / 64'), findsOneWidget);
    await tester.drag(find.text(palace).first, const Offset(900, 0));
    await _settle(tester);
    await tester.tap(find.text('Tất cả'));
    await _settle(tester);
    expect(find.textContaining('Hiển thị 64 / 64'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('chuyển lưới ↔ ma trận 8×8 vẫn giữ bộ lọc', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('8×8'));
    await _settle(tester);
    expect(find.textContaining('Thượng quái'), findsOneWidget);
    expect(find.text('Lưới'), findsOneWidget);
    await tester.tap(find.text('Lưới'));
    await _settle(tester);
    expect(find.textContaining('Hiển thị 64 / 64'), findsOneWidget);
    await _unmount(tester);
  });

  // Lỗi từng gặp: lưới đặt trong SliverLayoutBuilder nên hàm dựng chạy lại ở
  // MỌI khung hình cuộn, kéo theo dựng lại toàn bộ thẻ đang hiện (đo trên máy
  // ảo: dựng p50 6,9 ms so với ~1,5 ms ở các màn khác). Cuộn phải chỉ dựng
  // thêm hàng mới lọt vào màn hình, không đụng đến thẻ đã có.
  testWidgets(
    'cuộn lưới không dựng lại các thẻ quẻ đang hiện ở mỗi khung hình',
    (tester) async {
      await _pump(tester);
      final position = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(CustomScrollView),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      expect(position.maxScrollExtent, greaterThan(500));
      expect(find.byType(KdHexagramCard), findsWidgets);

      var rebuilt = 0;
      final previous = debugOnRebuildDirtyWidget;
      debugOnRebuildDirtyWidget = (element, builtOnce) {
        if (element.widget is KdHexagramCard) rebuilt++;
      };
      addTearDown(() => debugOnRebuildDirtyWidget = previous);

      // 12 bước nhỏ (1 px): chưa đủ để có hàng thẻ mới lọt vào vùng dựng sẵn.
      for (var i = 1; i <= 12; i++) {
        position.jumpTo(i.toDouble());
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(
        rebuilt,
        lessThanOrEqualTo(4),
        reason: 'dựng lại $rebuilt thẻ trong 12 khung hình cuộn',
      );
      await _unmount(tester);
    },
  );

  testWidgets('chạm một thẻ quẻ mở trang chi tiết đúng quẻ', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField), '#14');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    await tester.tap(find.text('Hỏa Thiên Đại Hữu'));
    await _settle(tester);
    expect(find.text('Chi Tiết & Giả Lập Quẻ'), findsOneWidget);
    expect(_repo.detailCalls, [14]);
    await _unmount(tester);
  });

  testWidgets(
    'mất mạng nhưng đã có bản lưu máy: vẫn xem được, không gọi mạng',
    (tester) async {
      await _pump(
        tester,
        setup: (repo, store) {
          repo.hexagramsError = KdException.of(KdErrorKind.offline);
          store.list = KdStoredHexagrams(kdLibrary().all, DateTime.now());
        },
      );
      expect(find.textContaining('Hiển thị 64 / 64'), findsOneWidget);
      expect(_repo.hexagramsCalls, 0);
      await _unmount(tester);
    },
  );

  testWidgets(
    'chưa có bản lưu và mất mạng: báo lỗi, bấm "Thử lại" thì tải được',
    (tester) async {
      await _pump(
        tester,
        setup: (repo, _) =>
            repo.hexagramsError = KdException.of(KdErrorKind.offline),
      );
      expect(find.text('Chưa tải được thư viện quẻ'), findsOneWidget);
      _repo.hexagramsError = null;
      await tester.tap(find.text('Thử lại'));
      await _settle(tester);
      expect(find.textContaining('Hiển thị 64 / 64'), findsOneWidget);
      await _unmount(tester);
    },
  );

  for (final width in [288.0, 320.0, 412.0]) {
    testWidgets('không tràn ở bề ngang $width, chữ lớn 1.6×', (tester) async {
      await _pump(tester, size: Size(width, 760), textScale: 1.6);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('8×8'));
      await _settle(tester);
      expect(tester.takeException(), isNull);
      await _unmount(tester);
    });
  }

  testWidgets('trợ năng: thư viện có vùng chạm và nhãn đạt chuẩn', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    await expectAccessible(tester);
    handle.dispose();
    await _unmount(tester);
  });
}
