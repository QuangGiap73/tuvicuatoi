import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kd_hexagram_store.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kinh_dich_repository.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_error.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_hexagram_sim_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_library_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_library_view_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/state/kd_library_state.dart';

import 'kd_cast_flow_fakes.dart';
import 'kd_fixtures.dart';
import 'kd_memory_store.dart';

ProviderContainer _container(FakeKdRepo repo, MemoryKdHexagramStore store) {
  final c = ProviderContainer(
    overrides: [
      kinhDichRepositoryProvider.overrideWithValue(repo),
      kdHexagramStoreProvider.overrideWithValue(store),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('thư viện 64 quẻ (kdHexagramIndexProvider)', () {
    test('chưa có bản lưu: tải mạng một lần rồi lưu máy', () async {
      final repo = FakeKdRepo();
      final store = MemoryKdHexagramStore();
      final c = _container(repo, store);
      final index = await c.read(kdHexagramIndexProvider.future);
      expect(index.all, hasLength(64));
      expect(repo.hexagramsCalls, 1);
      expect(store.listWrites, 1);
      expect(store.list!.isComplete, isTrue);
    });

    test('bản lưu còn tươi: dùng luôn, không gọi mạng', () async {
      final repo = FakeKdRepo();
      final store = MemoryKdHexagramStore()
        ..list = KdStoredHexagrams(kdLibrary().all, DateTime.now());
      final c = _container(repo, store);
      final index = await c.read(kdHexagramIndexProvider.future);
      expect(index.all, hasLength(64));
      expect(repo.hexagramsCalls, 0);
    });

    test('bản lưu đã cũ: lấy bản mới và ghi đè', () async {
      final repo = FakeKdRepo();
      final store = MemoryKdHexagramStore()
        ..list = KdStoredHexagrams(
          kdLibrary().all,
          DateTime.now().subtract(kdLibraryFreshFor + const Duration(days: 1)),
        );
      final c = _container(repo, store);
      await c.read(kdHexagramIndexProvider.future);
      expect(repo.hexagramsCalls, 1);
      expect(store.listWrites, 1);
    });

    test('bản lưu đã cũ nhưng mất mạng: vẫn dùng bản cũ', () async {
      final repo = FakeKdRepo()
        ..hexagramsError = KdException.of(KdErrorKind.offline);
      final store = MemoryKdHexagramStore()
        ..list = KdStoredHexagrams(
          kdLibrary().all,
          DateTime.now().subtract(const Duration(days: 60)),
        );
      final c = _container(repo, store);
      final index = await c.read(kdHexagramIndexProvider.future);
      expect(index.all, hasLength(64));
      expect(repo.hexagramsCalls, 1);
    });

    test('bản lưu thiếu quẻ bị bỏ qua', () async {
      final repo = FakeKdRepo();
      final store = MemoryKdHexagramStore()
        ..list = KdStoredHexagrams(
          kdLibrary().all.take(10).toList(),
          DateTime.now(),
        );
      final c = _container(repo, store);
      final index = await c.read(kdHexagramIndexProvider.future);
      expect(index.all, hasLength(64));
      expect(repo.hexagramsCalls, 1);
    });

    test('chưa có bản lưu và mất mạng: báo lỗi, thử lại được', () async {
      final repo = FakeKdRepo()
        ..hexagramsError = KdException.of(KdErrorKind.offline);
      final store = MemoryKdHexagramStore();
      final c = _container(repo, store);
      await expectLater(
        c.read(kdHexagramIndexProvider.future),
        throwsA(isA<KdException>()),
      );
      repo.hexagramsError = null;
      c.invalidate(kdHexagramIndexProvider);
      final index = await c.read(kdHexagramIndexProvider.future);
      expect(index.all, hasLength(64));
    });
  });

  group('chi tiết quẻ (kdHexagramDetailProvider)', () {
    test('lần đầu tải mạng rồi lưu máy, lần sau mở từ máy', () async {
      final repo = FakeKdRepo();
      final store = MemoryKdHexagramStore();
      final c = _container(repo, store);
      final sub = c.listen(kdHexagramDetailProvider(14), (_, _) {});
      final first = await c.read(kdHexagramDetailProvider(14).future);
      expect(first.hexagram.id, 14);
      expect(repo.detailCalls, [14]);
      expect(store.detailWrites, 1);
      sub.close();

      // Provider mới (như mở lại màn) với repo không còn mạng.
      final offline = FakeKdRepo()
        ..detailError = KdException.of(KdErrorKind.offline);
      final c2 = _container(offline, store);
      final again = await c2.read(kdHexagramDetailProvider(14).future);
      expect(again.lines, hasLength(6));
      expect(offline.detailCalls, isEmpty);
    });

    test('bản lưu hỏng hoặc sai quẻ thì tải lại từ máy chủ', () async {
      final repo = FakeKdRepo();
      final store = MemoryKdHexagramStore()
        ..details[14] = {'id': 3, 'lines': []};
      final c = _container(repo, store);
      final detail = await c.read(kdHexagramDetailProvider(14).future);
      expect(detail.hexagram.id, 14);
      expect(repo.detailCalls, [14]);
    });
  });

  group('bộ lọc thư viện (kdLibraryViewProvider)', () {
    test('đặt từ khóa, cung, kiểu hiển thị; cung rỗng là bỏ lọc', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      c.listen(kdLibraryViewProvider, (_, _) {});
      final n = c.read(kdLibraryViewProvider.notifier);
      expect(c.read(kdLibraryViewProvider).isFiltering, isFalse);
      n.setQuery('đại');
      n.setPalace('Càn');
      expect(c.read(kdLibraryViewProvider).isFiltering, isTrue);
      n.setPalace(null);
      expect(c.read(kdLibraryViewProvider).palace, isNull);
      expect(c.read(kdLibraryViewProvider).query, 'đại');
      n.toggleLayout();
      expect(c.read(kdLibraryViewProvider).layout, KdLibraryLayout.matrix);
      n.toggleLayout();
      expect(c.read(kdLibraryViewProvider).layout, KdLibraryLayout.grid);
    });
  });

  group('hào động giả lập (kdHexagramSimProvider)', () {
    test('bật / tắt từng hào, mỗi quẻ một bộ riêng, "Bỏ hết" xóa sạch', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      c.listen(kdHexagramSimProvider(14), (_, _) {});
      c.listen(kdHexagramSimProvider(1), (_, _) {});
      final n = c.read(kdHexagramSimProvider(14).notifier);
      n.toggle(3);
      n.toggle(5);
      expect(c.read(kdHexagramSimProvider(14)), {3, 5});
      expect(c.read(kdHexagramSimProvider(1)), isEmpty);
      n.toggle(3);
      expect(c.read(kdHexagramSimProvider(14)), {5});
      n.clear();
      expect(c.read(kdHexagramSimProvider(14)), isEmpty);
    });
  });
}
