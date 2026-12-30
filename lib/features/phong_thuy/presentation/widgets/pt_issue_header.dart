import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_loan_dau.dart';
import '../providers/pt_loan_dau_provider.dart';

/// Các cách lọc danh sách lỗi.
enum PtIssueFilter {
  all,
  selected,
  doorWind(PtLoanDauGroup.doorWind),
  kitchenWc(PtLoanDauGroup.kitchenWc),
  bedDesk(PtLoanDauGroup.bedDesk);

  const PtIssueFilter([this.group]);

  /// Nhóm lỗi của chip lọc theo nhóm; "Tất cả" và "Đã chọn" là null.
  final PtLoanDauGroup? group;

  bool shows(PtLoanDauItem item, Set<String> picked) => switch (this) {
    all => true,
    selected => picked.contains(item.code),
    _ => item.group == group,
  };
}

/// Dãy chip lọc; xuống dòng để thấy đủ cả năm lựa chọn.
class PtIssueFilterBar extends ConsumerWidget {
  const PtIssueFilterBar({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final PtIssueFilter value;
  final ValueChanged<PtIssueFilter> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(ptLoanDauProvider.select((s) => s.length));
    String label(PtIssueFilter f) => switch (f) {
      PtIssueFilter.all => 'Tất cả (${ptLoanDauItems.length})',
      PtIssueFilter.selected => 'Đã chọn ($count)',
      _ =>
        '${f.group!.label} '
            '(${ptLoanDauItems.where((i) => i.group == f.group).length})',
    };
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final f in PtIssueFilter.values)
          Semantics(
            button: true,
            selected: f == value,
            child: GestureDetector(
              key: ValueKey('pt-issue-filter-${f.name}'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(f),
              child: Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: f == value
                      ? HeritageColors.crimson
                      : HeritageColors.silkIvory,
                  border: Border.all(
                    color: f == value
                        ? HeritageColors.crimson
                        : HeritageColors.gold,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  label(f),
                  style: HeritageText.sans(
                    size: 11,
                    weight: 700,
                    color: f == value
                        ? HeritageColors.onCrimson
                        : HeritageColors.inkLabel,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Điểm "độ thoáng sáng" tính ngay tại máy (trùng công thức máy chủ), số lỗi
/// đã tích, nút bỏ chọn tất cả và thanh minh họa. Chiều cao không đổi khi tích
/// / bỏ tích, để danh sách bên dưới không nhảy khỏi ngón tay.
class PtIssueScorePanel extends ConsumerWidget {
  const PtIssueScorePanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final picked = ref.watch(ptLoanDauProvider);
    final score = ptLoanDauScore(picked);
    final scaler = MediaQuery.textScalerOf(context);
    return Container(
      key: const ValueKey('pt-issue-score'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7E9C8),
        border: Border.all(color: HeritageColors.gold),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'Điểm độ thoáng sáng hiện tại',
                  style: HeritageText.sans(size: 11.5, weight: 700),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${picked.length}/${ptLoanDauItems.length} lỗi',
                style: HeritageText.sans(
                  size: 11,
                  weight: 600,
                  color: HeritageColors.inkLabel,
                ),
              ),
            ],
          ),
          SizedBox(
            height: math.max(40, scaler.scale(32)),
            child: Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '$score / 100',
                      style: HeritageText.serif(
                        size: 22,
                        color: HeritageColors.crimson,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
                if (picked.isNotEmpty)
                  Flexible(
                    child: Semantics(
                      button: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: ref.read(ptLoanDauProvider.notifier).clear,
                        child: Container(
                          height: double.infinity,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(left: 12),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Bỏ chọn (${picked.length})',
                              style: HeritageText.sans(
                                size: 11.5,
                                weight: 700,
                                color: HeritageColors.crimson,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: ColoredBox(
              color: HeritageColors.silkIvory,
              child: SizedBox(
                height: 6,
                child: AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  alignment: Alignment.centerLeft,
                  widthFactor: score / 100,
                  child: const ColoredBox(color: HeritageColors.crimson),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
