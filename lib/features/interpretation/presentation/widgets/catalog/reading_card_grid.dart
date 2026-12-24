import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/interpretation_models.dart';
import '../../providers/reading_catalog_providers.dart';
import 'reading_section_card.dart';

/// Lưới thẻ 2 cột của nhóm đang chọn. Dựng lười theo hàng; mỗi hàng ép hai
/// thẻ cao bằng nhau nên không phải cố định chiều cao theo cỡ chữ.
class ReadingCardGrid extends ConsumerWidget {
  const ReadingCardGrid({required this.onOpen, super.key});

  final void Function(ReadingSection section) onOpen;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(readingTabSectionsProvider);
    final rows = (sections.length + 1) ~/ 2;
    return SliverList.builder(
      itemCount: rows,
      itemBuilder: (_, row) {
        final first = sections[row * 2];
        final secondIndex = row * 2 + 1;
        final second = secondIndex < sections.length
            ? sections[secondIndex]
            : null;
        return Padding(
          padding: const EdgeInsets.only(bottom: _gap),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ReadingSectionCard(
                    key: ValueKey(first.id),
                    section: first,
                    onOpen: () => onOpen(first),
                  ),
                ),
                const SizedBox(width: _gap),
                Expanded(
                  child: second == null
                      ? const SizedBox.shrink()
                      : ReadingSectionCard(
                          key: ValueKey(second.id),
                          section: second,
                          onOpen: () => onOpen(second),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
