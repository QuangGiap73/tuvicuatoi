import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_search_field.dart';
import '../../../domain/kd_hexagram_index.dart';
import '../../../state/kd_library_state.dart';
import '../../providers/kd_library_view_provider.dart';

/// Ô tìm kiếm + nút đổi lưới ↔ ma trận + chip lọc 8 cung. Tìm kiếm chạy ngay
/// trên máy (64 quẻ) nên chỉ chờ một nhịp ngắn sau phím gõ cuối.
class KdLibraryControls extends StatelessWidget {
  const KdLibraryControls({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      RepaintBoundary(child: _SearchRow()),
      SizedBox(height: 10),
      RepaintBoundary(child: _PalaceChips()),
    ],
  );
}

class _SearchRow extends ConsumerStatefulWidget {
  const _SearchRow();

  @override
  ConsumerState<_SearchRow> createState() => _SearchRowState();
}

class _SearchRowState extends ConsumerState<_SearchRow> {
  static const _debounce = Duration(milliseconds: 180);

  final _controller = TextEditingController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.text = ref.read(kdLibraryViewProvider).query;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _apply(String value) {
    if (mounted) ref.read(kdLibraryViewProvider.notifier).setQuery(value);
  }

  @override
  Widget build(BuildContext context) {
    final matrix = ref.watch(
      kdLibraryViewProvider.select((v) => v.layout == KdLibraryLayout.matrix),
    );
    return Row(
      children: [
        Expanded(
          child: HeritageSearchField(
            controller: _controller,
            hint: 'Tìm tên quẻ, #1–#64...',
            onChanged: (v) {
              _timer?.cancel();
              _timer = Timer(_debounce, () => _apply(v));
            },
            onSubmitted: (v) {
              _timer?.cancel();
              _apply(v);
            },
            onCleared: () {
              _timer?.cancel();
              _apply('');
            },
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: matrix
              ? 'Đang xem ma trận 8×8, chuyển sang lưới'
              : 'Chuyển sang ma trận 8×8',
          excludeSemantics: true,
          child: HeritageCapsButton(
            label: matrix ? 'Lưới' : '8×8',
            size: HeritageCapsSize.pill,
            fontSize: 12,
            horizontalPadding: 14,
            onPressed: ref.read(kdLibraryViewProvider.notifier).toggleLayout,
          ),
        ),
      ],
    );
  }
}

class _PalaceChips extends ConsumerWidget {
  const _PalaceChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(kdLibraryViewProvider.select((v) => v.palace));
    final notifier = ref.read(kdLibraryViewProvider.notifier);
    Widget chip(String label, bool on, VoidCallback tap) => Semantics(
      selected: on,
      child: HeritageCapsButton(
        label: label,
        size: HeritageCapsSize.pill,
        fontSize: 11,
        horizontalPadding: 14,
        tone: on ? HeritageTone.crimson : HeritageTone.gold,
        onPressed: tap,
      ),
    );
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kdPalaceNames.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          if (i == 0) {
            return chip(
              'Tất cả',
              selected == null,
              () => notifier.setPalace(null),
            );
          }
          final name = kdPalaceNames[i - 1];
          return chip(name, selected == name, () => notifier.setPalace(name));
        },
      ),
    );
  }
}
