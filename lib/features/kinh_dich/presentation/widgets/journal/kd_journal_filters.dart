import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_search_field.dart';
import '../../../domain/kd_cast_request.dart';
import '../../../domain/kd_interpretation.dart';
import '../../providers/kd_journal_provider.dart';

/// Ô tìm kiếm + chip lọc lĩnh vực / cách gieo của Sổ Quẻ. Tìm kiếm chạy ở máy
/// chủ nên chờ người dùng ngừng gõ rồi mới gọi.
class KdJournalFilters extends StatelessWidget {
  const KdJournalFilters({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      RepaintBoundary(child: _SearchField()),
      SizedBox(height: 10),
      RepaintBoundary(child: _DomainChips()),
      _MethodChips(),
    ],
  );
}

class _SearchField extends ConsumerStatefulWidget {
  const _SearchField();

  @override
  ConsumerState<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<_SearchField> {
  static const _debounce = Duration(milliseconds: 450);

  final _controller = TextEditingController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Quay lại tab thì ô hiện lại từ khóa đang lọc.
    _controller.text = ref.read(kdJournalProvider).filter.query;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _apply(String value) {
    if (mounted) ref.read(kdJournalProvider.notifier).setQuery(value);
  }

  void _onChanged(String value) {
    _timer?.cancel();
    _timer = Timer(_debounce, () => _apply(value));
  }

  @override
  Widget build(BuildContext context) => HeritageSearchField(
    controller: _controller,
    hint: 'Tìm theo câu hỏi, tên quẻ, ghi chú...',
    onChanged: _onChanged,
    onSubmitted: (v) {
      _timer?.cancel();
      _apply(v);
    },
    onCleared: () {
      _timer?.cancel();
      _apply('');
    },
  );
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: HeritageCapsButton(
      label: label,
      size: HeritageCapsSize.pill,
      fontSize: 11,
      horizontalPadding: 14,
      tone: selected ? HeritageTone.crimson : HeritageTone.gold,
      onPressed: onTap,
    ),
  );
}

class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 32,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: children.length,
      separatorBuilder: (_, _) => const SizedBox(width: 6),
      itemBuilder: (_, i) => children[i],
    ),
  );
}

class _DomainChips extends ConsumerWidget {
  const _DomainChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(kdJournalProvider.select((s) => s.countsByDomain));
    final selected = ref.watch(
      kdJournalProvider.select((s) => s.filter.domain),
    );
    final notifier = ref.read(kdJournalProvider.notifier);
    final domains = [
      for (final d in KdDomain.values)
        if (d != KdDomain.auto && (counts[d.api] ?? 0) > 0) d,
    ];
    // Chỉ có một lĩnh vực thì lọc không có ý nghĩa.
    if (domains.length < 2 && selected == null) return const SizedBox.shrink();
    return _ChipRow(
      children: [
        _Chip(
          label: 'Tất cả',
          selected: selected == null,
          onTap: () => notifier.setDomain(null),
        ),
        for (final d in domains)
          _Chip(
            label: '${d.label} · ${counts[d.api]}',
            selected: selected == d.api,
            onTap: () => notifier.setDomain(d.api),
          ),
      ],
    );
  }
}

class _MethodChips extends ConsumerWidget {
  const _MethodChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(kdJournalProvider.select((s) => s.countsByMethod));
    final selected = ref.watch(
      kdJournalProvider.select((s) => s.filter.method),
    );
    final notifier = ref.read(kdJournalProvider.notifier);
    final methods = [
      for (final m in KdMethod.values)
        if ((counts[m.api] ?? 0) > 0) m,
    ];
    // Mới có một cách gieo thì không cần lọc theo cách gieo.
    if (methods.length < 2 && selected == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: _ChipRow(
        children: [
          _Chip(
            label: 'Mọi cách gieo',
            selected: selected == null,
            onTap: () => notifier.setMethod(null),
          ),
          for (final m in methods)
            _Chip(
              label: '${m.label} · ${counts[m.api]}',
              selected: selected == m.api,
              onTap: () => notifier.setMethod(m.api),
            ),
        ],
      ),
    );
  }
}
