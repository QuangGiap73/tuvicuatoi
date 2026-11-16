import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/interpretation/data/interpretation_repository.dart';
import 'package:tuvicuatoi/features/interpretation/domain/interpretation_models.dart';
import 'package:tuvicuatoi/features/interpretation/domain/interpretation_section_content_resolver.dart';
import 'package:tuvicuatoi/features/interpretation/presentation/controllers/interpretation_controller.dart';
import 'package:tuvicuatoi/features/interpretation/presentation/state/interpretation_state.dart';

void main() {
  const chartId = 'chart-id';
  const first = ReadingSection(
    id: 'first',
    groupSlug: 'tong_quan_ban_menh',
    groupTitle: 'Tổng quan',
    sectionSlug: 'ban_menh_va_than',
    title: 'Bản mệnh và thân',
    subtitle: '',
    summary: '',
    iconName: '',
    coinCost: 100,
    order: 1,
  );
  const second = ReadingSection(
    id: 'second',
    groupSlug: 'tong_quan_ban_menh',
    groupTitle: 'Tổng quan',
    sectionSlug: 'am_duong_ngu_hanh',
    title: 'Âm dương ngũ hành',
    subtitle: '',
    summary: '',
    iconName: '',
    coinCost: 100,
    order: 2,
  );

  String keyOf(ReadingSection section) =>
      '$chartId:${section.groupSlug}:${section.sectionSlug}:chuyen-sau';

  String everydayKeyOf(ReadingSection section) =>
      '$chartId:${section.groupSlug}:${section.sectionSlug}:doi-thuong';

  ProviderContainer containerFor(_FakeInterpretationRepository repository) {
    final container = ProviderContainer(
      overrides: [
        interpretationRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    container
        .read(interpretationControllerProvider.notifier)
        .openContext(
          const InterpretationChartContext(
            name: 'Lá số kiểm thử',
            chartId: chartId,
            chartData: {'fullName': 'Kiểm thử'},
          ),
        );
    return container;
  }

  test(
    'POST keys do not unlock until GET confirms canonical permission',
    () async {
      final repository = _FakeInterpretationRepository(
        postKeys: {keyOf(first)},
        permissionsAfterPost: const {},
      );
      final container = containerFor(repository);
      await Future<void>.delayed(Duration.zero);

      final result = await container
          .read(interpretationControllerProvider.notifier)
          .unlock(first);
      final controller = container.read(
        interpretationControllerProvider.notifier,
      );

      expect(result, isNotNull);
      expect(controller.isUnlocked(first), isFalse);
      expect(controller.statusFor(first), UnlockStatus.syncing);
      expect(
        container.read(interpretationControllerProvider).unlockError,
        contains('đang đồng bộ quyền đọc'),
      );

      repository.permissions = {keyOf(first)};
      await controller.loadSections();

      expect(controller.isUnlocked(first), isTrue);
      expect(controller.hasReadableContent(first), isFalse);
      expect(controller.statusFor(first), UnlockStatus.syncing);
    },
  );

  test('bundle unlock grants only sections confirmed by GET', () async {
    final repository = _FakeInterpretationRepository(
      postKeys: {keyOf(first), keyOf(second)},
      permissionsAfterPost: {keyOf(first)},
    );
    final container = containerFor(repository);
    await Future<void>.delayed(Duration.zero);

    final result = await container
        .read(interpretationControllerProvider.notifier)
        .unlockBundle(const [first, second]);
    final controller = container.read(
      interpretationControllerProvider.notifier,
    );

    expect(result?.cost, 180);
    expect(result?.saveCost, 20);
    expect(result?.balance, 820);
    expect(controller.isUnlocked(first), isTrue);
    expect(controller.hasReadableContent(first), isFalse);
    expect(controller.statusFor(first), UnlockStatus.syncing);
    expect(controller.isUnlocked(second), isFalse);
    expect(controller.statusFor(second), UnlockStatus.syncing);
  });

  test(
    'confirmed unlock refreshes full content and removes the paywall state',
    () async {
      final repository = _FakeInterpretationRepository(
        postKeys: {keyOf(first)},
        permissionsAfterPost: {keyOf(first)},
        generatedData: const InterpretationData(
          rawData: {
            'overviewTopics': [
              {
                'sectionSlug': 'ban_menh_va_than',
                'summary': 'Preview before purchase.',
                'isUnlocked': false,
              },
            ],
          },
        ),
        generatedAfterUnlock: const InterpretationData(
          rawData: {
            'overviewTopics': [
              {
                'sectionSlug': 'ban_menh_va_than',
                'summary': 'Full introduction.',
                'isUnlocked': true,
                'items': [
                  {
                    'title': 'Detailed destiny',
                    'content':
                        'Complete paid interpretation returned after unlock.',
                  },
                ],
              },
            ],
          },
        ),
      );
      final container = containerFor(repository);
      await Future<void>.delayed(Duration.zero);
      final controller = container.read(
        interpretationControllerProvider.notifier,
      );
      final catalogCallsBeforeUnlock = repository.catalogCallCount;

      expect(controller.isUnlocked(first), isFalse);

      await controller.unlock(first);

      final state = container.read(interpretationControllerProvider);
      final content = const InterpretationSectionContentResolver().resolve(
        section: first,
        interpretation: state.interpretation!,
        chartData: state.context!.chartData,
      );
      expect(controller.isUnlocked(first), isTrue);
      expect(controller.statusFor(first), UnlockStatus.unlocked);
      expect(
        content.fullContent,
        contains('Complete paid interpretation returned after unlock.'),
      );
      expect(content.displayContent, isNot(contains('Mở khóa bằng Xu')));
      expect(repository.generateCallCount, greaterThanOrEqualTo(2));
      expect(repository.unlockReadCallCount, greaterThanOrEqualTo(1));
      expect(repository.catalogCallCount, catalogCallsBeforeUnlock + 1);
    },
  );

  test(
    'one purchase grants both reading modes when catalog confirms it',
    () async {
      final repository = _FakeInterpretationRepository(
        postKeys: {everydayKeyOf(first)},
        permissionsAfterPost: {everydayKeyOf(first)},
        generatedData: const InterpretationData(
          personalityCore: 'Locked preview.',
        ),
        generatedAfterUnlock: const InterpretationData(
          personalityCore: 'Full content shared by both modes.',
        ),
      );
      final container = containerFor(repository);
      await Future<void>.delayed(Duration.zero);
      final controller = container.read(
        interpretationControllerProvider.notifier,
      );

      expect(repository.generatedModes, contains(InterpretationMode.deep));

      controller.changeMode(InterpretationMode.everyday);
      await Future<void>.delayed(Duration.zero);

      expect(
        container.read(interpretationControllerProvider).mode,
        InterpretationMode.everyday,
      );
      expect(repository.generatedModes, contains(InterpretationMode.everyday));

      await controller.unlock(first);

      expect(repository.unlockModes.last, InterpretationMode.everyday);
      expect(controller.isUnlocked(first), isTrue);

      controller.changeMode(InterpretationMode.deep);
      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(controller.isUnlocked(first), isTrue);
      expect(
        container
            .read(interpretationControllerProvider)
            .interpretation
            ?.personalityCore,
        'Full content shared by both modes.',
      );
    },
  );

  test(
    'bundle refreshes the other mode instead of keeping its paid teaser',
    () async {
      const teaser = InterpretationData(
        rawData: {
          'overviewTopics': [
            {
              'sectionSlug': 'ban_menh_va_than',
              'summary': 'Locked teaser. (Mở khóa bằng Xu để xem tiếp)',
              'isUnlocked': false,
            },
          ],
        },
      );
      const full = InterpretationData(
        rawData: {
          'overviewTopics': [
            {
              'sectionSlug': 'ban_menh_va_than',
              'summary': 'Full introduction.',
              'isUnlocked': true,
              'items': [
                {
                  'title': 'Full article',
                  'content': 'Complete content in the selected reading mode.',
                },
              ],
            },
          ],
        },
      );
      final repository = _FakeInterpretationRepository(
        postKeys: {everydayKeyOf(first)},
        permissionsAfterPost: {everydayKeyOf(first)},
        generatedData: teaser,
        generatedAfterUnlock: full,
        deepTeaserResponsesAfterUnlock: 1,
      );
      final container = containerFor(repository);
      await Future<void>.delayed(Duration.zero);
      final controller = container.read(
        interpretationControllerProvider.notifier,
      );

      controller.changeMode(InterpretationMode.everyday);
      await Future<void>.delayed(Duration.zero);
      await controller.unlockBundle(const [first]);

      controller.changeMode(InterpretationMode.deep);
      await Future<void>.delayed(const Duration(milliseconds: 1800));

      final state = container.read(interpretationControllerProvider);
      final content = const InterpretationSectionContentResolver().resolve(
        section: first,
        interpretation: state.interpretation!,
        chartData: state.context!.chartData,
      );
      expect(controller.isUnlocked(first), isTrue);
      expect(content.fullContent, contains('Complete content'));
      expect(
        state.contentSyncByMode[InterpretationMode.deep],
        ContentSyncStatus.ready,
      );
    },
  );

  test(
    'saved chart keeps stored interpretation when engine rejects chart',
    () async {
      const saved = InterpretationData(
        personalityCore: 'Stored personal interpretation',
      );
      final repository = _FakeInterpretationRepository(
        postKeys: const {},
        permissionsAfterPost: const {},
        savedData: saved,
        throwOnGenerate: true,
      );
      final container = containerFor(repository);
      await Future<void>.delayed(Duration.zero);
      final controller = container.read(
        interpretationControllerProvider.notifier,
      );

      controller.changeMode(InterpretationMode.everyday);
      await Future<void>.delayed(Duration.zero);

      final state = container.read(interpretationControllerProvider);
      expect(state.interpretation?.personalityCore, saved.personalityCore);
      expect(state.contentError, contains('Đang hiển thị nội dung dự phòng'));
    },
  );
}

class _FakeInterpretationRepository extends InterpretationRepository {
  _FakeInterpretationRepository({
    required this.postKeys,
    required this.permissionsAfterPost,
    this.savedData = const InterpretationData(),
    this.throwOnGenerate = false,
    this.generatedData,
    this.generatedAfterUnlock,
    this.deepTeaserResponsesAfterUnlock = 0,
  }) : super(Dio());

  final Set<String> postKeys;
  final Set<String> permissionsAfterPost;
  final InterpretationData savedData;
  final bool throwOnGenerate;
  final InterpretationData? generatedData;
  final InterpretationData? generatedAfterUnlock;
  int deepTeaserResponsesAfterUnlock;
  Set<String> permissions = {};
  int generateCallCount = 0;
  int catalogCallCount = 0;
  int unlockReadCallCount = 0;
  final List<InterpretationMode> generatedModes = [];
  final List<InterpretationMode> unlockModes = [];

  @override
  Future<List<ReadingSection>> getSections({CancelToken? cancelToken}) async =>
      const [];

  @override
  Future<ReadingCatalog> getCatalog({
    String? chartId,
    CancelToken? cancelToken,
  }) async {
    catalogCallCount++;
    ReadingSection section(String slug, int order) => ReadingSection(
      id: slug,
      groupSlug: 'tong_quan_ban_menh',
      groupTitle: 'Tổng quan',
      sectionSlug: slug,
      title: slug,
      subtitle: '',
      summary: '',
      iconName: '',
      coinCost: 100,
      order: order,
      isUnlocked: permissions.any((key) => key.contains(':$slug:')),
      hasUnlockState: true,
    );

    final sections = [
      section('ban_menh_va_than', 1),
      section('am_duong_ngu_hanh', 2),
    ];
    return ReadingCatalog(
      sections: sections,
      pricing: const ReadingPricing(buyOneGetBothModes: true),
    );
  }

  @override
  Future<Set<String>> getUnlocks({
    required String chartId,
    CancelToken? cancelToken,
  }) async {
    unlockReadCallCount++;
    return Set.unmodifiable(permissions);
  }

  @override
  Future<InterpretationData> getSavedInterpretation({
    required String chartId,
    CancelToken? cancelToken,
  }) async => savedData;

  @override
  Future<InterpretationData> generate({
    required Map<String, dynamic> chartData,
    required InterpretationMode mode,
    DateTime? readingDate,
    CancelToken? cancelToken,
  }) async {
    generateCallCount++;
    if (throwOnGenerate) {
      throw const InterpretationException(
        'Dữ liệu lá số không hợp lệ hoặc chưa đủ 12 cung',
        statusCode: 422,
      );
    }
    generatedModes.add(mode);
    if (permissions.isNotEmpty &&
        mode == InterpretationMode.deep &&
        deepTeaserResponsesAfterUnlock > 0) {
      deepTeaserResponsesAfterUnlock--;
      return generatedData ?? const InterpretationData();
    }
    if (permissions.isNotEmpty && generatedAfterUnlock != null) {
      return generatedAfterUnlock!;
    }
    if (generatedData != null) return generatedData!;
    return InterpretationData(
      aiShortSummary: mode.apiValue,
      rawData: {'mode': mode.apiValue},
    );
  }

  @override
  Future<ReadingUnlockResult> unlock({
    required String chartId,
    required InterpretationMode mode,
    required ReadingSection section,
    String? voucherCode,
    CancelToken? cancelToken,
  }) async {
    unlockModes.add(mode);
    permissions = Set.of(permissionsAfterPost);
    return ReadingUnlockResult(
      wasAlreadyUnlocked: false,
      balance: 900,
      cost: 100,
      saveCost: 0,
      unlockedKeys: postKeys,
    );
  }

  @override
  Future<ReadingUnlockResult> unlockBundle({
    required String chartId,
    required InterpretationMode mode,
    required List<ReadingSection> sections,
    String scope = 'bundle',
    String? voucherCode,
    CancelToken? cancelToken,
  }) async {
    unlockModes.add(mode);
    permissions = Set.of(permissionsAfterPost);
    return ReadingUnlockResult(
      wasAlreadyUnlocked: false,
      balance: 820,
      cost: 180,
      saveCost: 20,
      unlockedKeys: postKeys,
    );
  }
}
