import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../providers/article_providers.dart';

/// Hàng chip chuyên mục. Tên chuyên mục lấy từ `categories` của máy chủ nên
/// máy chủ thêm chuyên mục mới thì chip tự có.
class LibraryCategoryChips extends ConsumerWidget {
  const LibraryCategoryChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(
      articleCatalogControllerProvider.select(
        (state) => state.catalog?.categories ?? const <String>[],
      ),
    );
    final selected = ref.watch(
      articleFilterControllerProvider.select((state) => state.category),
    );
    final items = <String>{'Tất cả', ...categories}.toList(growable: false);
    if (items.length < 2) return const SizedBox.shrink();
    return RepaintBoundary(
      child: SizedBox(
        height: 34,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 6),
          itemBuilder: (_, index) {
            final category = items[index];
            final active = category == selected;
            return Semantics(
              selected: active,
              child: HeritageCapsButton(
                label: category,
                size: HeritageCapsSize.pill,
                fontSize: 11,
                horizontalPadding: 14,
                tone: active ? HeritageTone.crimson : HeritageTone.gold,
                onPressed: () => ref
                    .read(articleFilterControllerProvider.notifier)
                    .selectCategory(category),
              ),
            );
          },
        ),
      ),
    );
  }
}
