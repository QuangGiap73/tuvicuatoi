import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_spinner.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/pt_error.dart';
import '../../state/pt_advisor_state.dart';
import '../providers/pt_advisor_provider.dart';
import '../providers/pt_entitlement_provider.dart';
import '../pt_advisor_actions.dart';
import 'pt_advisor_card.dart';

/// Nút xin tư vấn, trạng thái đang chờ và thông báo lỗi.
class PtAdvisorSubmit extends ConsumerWidget {
  const PtAdvisorSubmit({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final advice = ref.watch(ptAdviceProvider);
    if (advice.running) return const _Running();
    final signedIn = ref.watch(authSessionUserIdProvider) != null;
    final (checking, purchasing) = ref.watch(
      ptEntitlementProvider.select(
        (s) => (s.loading && s.entitlement == null, s.purchasing),
      ),
    );
    final stale =
        advice.advice != null &&
        advice.isStale(ref.watch(ptAdviseHouseProvider));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (advice.phase == PtAdvicePhase.failed) ...[
          _Failure(error: advice.error!, uncertain: advice.uncertain),
          const SizedBox(height: 10),
        ],
        HeritageCapsButton(
          key: const ValueKey('pt-advice-submit'),
          label: stale
              ? 'Cập Nhật Tư Vấn Kiến Trúc'
              : 'Nhận Tư Vấn Kiến Trúc Đời Thường',
          expand: true,
          shrinkLabel: true,
          onPressed: purchasing || (signedIn && checking)
              ? null
              : () => PtAdvisorActions.submit(context, ref),
        ),
      ],
    );
  }
}

class _Running extends StatelessWidget {
  const _Running();

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: PtAdvisorCard(
      child: Row(
        children: [
          const HeritageSpinner(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Đang tổng hợp gợi ý...',
                  style: ptAdvisorBody(size: 13, weight: 700),
                ),
                Text(
                  'Có thể mất đến một phút. Bạn cứ xem phần khác, bài sẽ hiện '
                  'ở đây.',
                  style: ptAdvisorBody(
                    size: 11,
                    color: HeritageColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Failure extends ConsumerWidget {
  const _Failure({required this.error, required this.uncertain});

  final PtException error;
  final bool uncertain;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    liveRegion: true,
    child: PtAdvisorCard(
      border: HeritageColors.crimson,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            error.message,
            style: ptAdvisorBody(weight: 700, color: HeritageColors.crimson),
          ),
          if (uncertain)
            Text(
              'Chưa nhận được bài. Máy chủ có thể đã trừ Xu hoặc lượt, hãy xem '
              'lại số dư ở trên trước khi bấm lại.',
              style: ptAdvisorBody(color: HeritageColors.inkMuted),
            ),
          if (error.kind == PtErrorKind.insufficientCoins)
            PtAdvisorLink(
              label: 'Nạp Xu ngay →',
              onTap: () => PtAdvisorActions.topUp(context, ref),
            ),
        ],
      ),
    ),
  );
}
