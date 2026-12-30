import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../domain/pt_loan_dau.dart';
import '../../state/pt_hub_state.dart';
import '../providers/pt_hub_provider.dart';
import '../providers/pt_loan_dau_provider.dart';
import 'pt_issue_card.dart';
import 'pt_issue_header.dart';

/// Phần 4 — Lỗi Nhà Ở: tích 12 lỗi bố cục, xem điểm độ thoáng sáng và cách xử
/// lý. Lỗi đã tích được gửi kèm khi phân tích nên điểm chung và gợi ý ở Bản Đồ
/// 9 Góc cũng tính theo.
class PtPartIssues extends ConsumerStatefulWidget {
  const PtPartIssues({required this.onNext, super.key});

  /// Sang phần Tư Vấn.
  final VoidCallback onNext;

  @override
  ConsumerState<PtPartIssues> createState() => _PtPartIssuesState();
}

class _PtPartIssuesState extends ConsumerState<PtPartIssues> {
  PtIssueFilter _filter = PtIssueFilter.all;

  void _setFilter(PtIssueFilter f) => setState(() => _filter = f);

  @override
  Widget build(BuildContext context) {
    final researcher =
        ref.watch(ptViewSettingsProvider.select((s) => s.mode)) ==
        PtViewMode.researcher;
    // Chỉ lọc "Đã chọn" mới cần dựng lại cả danh sách khi tích / bỏ tích.
    final picked = _filter == PtIssueFilter.selected
        ? ref.watch(ptLoanDauProvider)
        : const <String>{};
    final items = [
      for (final item in ptLoanDauItems)
        if (_filter.shows(item, picked)) item,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          researcher
              ? 'Kiểm Tra 12 Lỗi Hình Thế Loan Đầu Đô Thị'
              : 'Kiểm Tra 12 Lỗi Bố Cục Nhà Ở',
          style: HeritageText.serif(
            size: 16,
            color: HeritageColors.crimson,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Đánh dấu những điểm đang gặp tại ngôi nhà của bạn để hệ thống chấm '
          'điểm độ thoáng sáng và gợi ý khắc phục thực tế.',
          style: HeritageText.sans(
            size: 12,
            color: HeritageColors.inkMuted,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 12),
        PtIssueFilterBar(value: _filter, onChanged: _setFilter),
        const SizedBox(height: 10),
        const PtIssueScorePanel(),
        const SizedBox(height: 10),
        if (items.isEmpty)
          _NothingPicked(onViewAll: () => _setFilter(PtIssueFilter.all))
        else
          for (final item in items) ...[
            PtIssueCard(
              key: ValueKey(item.code),
              item: item,
              researcher: researcher,
            ),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 4),
        const _Total(),
        HeritageCapsButton(
          label: 'Nhận Tư Vấn Kiến Trúc Đời Thường →',
          expand: true,
          shrinkLabel: true,
          onPressed: widget.onNext,
        ),
      ],
    );
  }
}

/// Nhắc lại điểm ngay trên nút cuối trang (đầu trang đã cuộn khuất).
class _Total extends ConsumerWidget {
  const _Total();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final picked = ref.watch(ptLoanDauProvider);
    if (picked.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        'Điểm độ thoáng sáng: ${ptLoanDauScore(picked)} / 100 · '
        '${picked.length}/${ptLoanDauItems.length} lỗi',
        key: const ValueKey('pt-issue-total'),
        textAlign: TextAlign.center,
        style: HeritageText.sans(
          size: 12,
          weight: 700,
          color: HeritageColors.crimson,
        ),
      ),
    );
  }
}

class _NothingPicked extends StatelessWidget {
  const _NothingPicked({required this.onViewAll});

  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      color: HeritageColors.silkIvory,
      border: Border.all(color: HeritageColors.gold),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Bạn chưa đánh dấu lỗi không gian nào — chuyển về danh sách đầy đủ '
          'để kiểm tra từng mục tại ngôi nhà.',
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 12,
            color: HeritageColors.inkMuted,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        HeritageCapsButton(
          label: 'Xem toàn bộ ${ptLoanDauItems.length} tiêu chí',
          tone: HeritageTone.gold,
          expand: true,
          shrinkLabel: true,
          onPressed: onViewAll,
        ),
      ],
    ),
  );
}
