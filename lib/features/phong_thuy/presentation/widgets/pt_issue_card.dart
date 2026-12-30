import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_loan_dau.dart';
import '../providers/pt_loan_dau_provider.dart';

/// Một lỗi bố cục: chạm cả thẻ để tích / bỏ tích. Đã tích thì hiện cách xử lý
/// và số điểm bị trừ ngay tại chỗ, khỏi phải cuộn lên xem điểm.
class PtIssueCard extends ConsumerWidget {
  const PtIssueCard({required this.item, required this.researcher, super.key});

  final PtLoanDauItem item;

  /// Chuyên sâu dùng cách nói cổ học, Phổ thông dùng lời đời thường.
  final bool researcher;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(
      ptLoanDauProvider.select((s) => s.contains(item.code)),
    );
    final description = researcher ? item.classical : item.friendly;

    void toggle() {
      HapticFeedback.selectionClick();
      ref.read(ptLoanDauProvider.notifier).toggle(item.code);
    }

    return Semantics(
      container: true,
      checked: on,
      label:
          '${item.title}. $description'
          '${on ? ' Cách xử lý: ${item.mitigation}' : ''}',
      onTap: toggle,
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('pt-issue-${item.code}'),
        behavior: HitTestBehavior.opaque,
        onTap: toggle,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: on ? const Color(0xFFFCF2EE) : HeritageColors.silkIvory,
            border: Border.all(
              color: on ? HeritageColors.crimson : HeritageColors.gold,
              width: on ? 1.4 : 1,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Box(on: on),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: HeritageText.sans(
                            size: 12,
                            weight: 700,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          description,
                          style: HeritageText.sans(
                            size: 11,
                            color: HeritageColors.inkMuted,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (on) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF4EE),
                    border: Border.all(color: const Color(0xFFB9D7C5)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Cách xử lý: ',
                          style: HeritageText.sans(
                            size: 11,
                            weight: 700,
                            color: const Color(0xFF214B36),
                          ),
                        ),
                        TextSpan(
                          text: item.mitigation,
                          style: HeritageText.sans(
                            size: 11,
                            color: const Color(0xFF214B36),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Trừ ${item.penalty} điểm thoáng sáng',
                  textAlign: TextAlign.right,
                  style: HeritageText.sans(
                    size: 10.5,
                    weight: 700,
                    color: HeritageColors.crimson,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Ô tích vuông (vẽ riêng để không bị theme tối của ứng dụng đổi màu).
class _Box extends StatelessWidget {
  const _Box({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) => Container(
    width: 22,
    height: 22,
    decoration: BoxDecoration(
      color: on ? HeritageColors.crimson : const Color(0xFFFFFDF7),
      border: Border.all(
        color: on ? HeritageColors.crimson : HeritageColors.inkMuted,
        width: 1.4,
      ),
      borderRadius: BorderRadius.circular(6),
    ),
    child: on
        ? const Icon(
            Icons.check_rounded,
            size: 16,
            color: HeritageColors.onCrimson,
          )
        : null,
  );
}
