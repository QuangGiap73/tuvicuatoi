import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_search_field.dart';
import '../../domain/archive.dart';
import '../controllers/archive_providers.dart';

/// Ô tìm kiếm + chip lọc theo trụ cột. Hai phần tách riêng để gõ chữ không
/// dựng lại hàng chip và đổi chip không dựng lại ô tìm kiếm.
class SoMenhArchiveControls extends StatelessWidget {
  const SoMenhArchiveControls({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      RepaintBoundary(child: _SearchField()),
      SizedBox(height: 10),
      RepaintBoundary(child: _FilterChips()),
    ],
  );
}

class _SearchField extends ConsumerStatefulWidget {
  const _SearchField();

  @override
  ConsumerState<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<_SearchField> {
  /// Chờ người dùng ngừng gõ rồi mới lọc, tránh dựng lại danh sách mỗi phím.
  static const _debounce = Duration(milliseconds: 220);

  final _controller = TextEditingController();
  Timer? _timer;

  /// Bấm nút xoá thì bỏ lọc ngay, không chờ độ trễ gõ phím.
  void _clear() {
    _timer?.cancel();
    ref.read(archiveQueryProvider.notifier).set('');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _timer?.cancel();
    _timer = Timer(_debounce, () {
      if (mounted) ref.read(archiveQueryProvider.notifier).set(value);
    });
  }

  @override
  Widget build(BuildContext context) => HeritageSearchField(
    controller: _controller,
    hint: 'Tìm lá số theo tên, bản mệnh, ngày sinh...',
    onChanged: _onChanged,
    onCleared: _clear,
  );
}

class _FilterChips extends ConsumerWidget {
  const _FilterChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(archiveFilterProvider);
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: ArchiveFilter.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final item = ArchiveFilter.values[i];
          return Semantics(
            selected: item == filter,
            child: HeritageCapsButton(
              label: item.label,
              size: HeritageCapsSize.pill,
              fontSize: 11,
              horizontalPadding: 14,
              tone: item == filter ? HeritageTone.crimson : HeritageTone.gold,
              onPressed: () =>
                  ref.read(archiveFilterProvider.notifier).select(item),
            ),
          );
        },
      ),
    );
  }
}
