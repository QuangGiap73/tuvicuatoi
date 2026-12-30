import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/heritage_spinner.dart';
import '../../../../ai_chat/presentation/widgets/chat_answer_body.dart';
import '../../../../auth/presentation/controllers/auth_controller.dart';
import '../../../domain/kd_entitlement.dart';
import '../../../state/kd_interpret_state.dart';
import '../../kd_result_actions.dart';
import '../../providers/kd_entitlement_provider.dart';
import '../../providers/kd_interpret_provider.dart';
import '../../providers/kd_result_provider.dart';
import 'kd_domain_chips.dart';
import 'kd_section_label.dart';
import 'kd_unlock_sheet.dart';

/// Khối "Luận giải chuyên sâu" của lá quẻ: khóa (khách / chưa luận giải), đang
/// chạy, có bài luận, hoặc lỗi.
class KdInterpretCard extends ConsumerWidget {
  const KdInterpretCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(kdInterpretProvider);
    return HeritageFrame(
      fillWidth: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const KdSectionLabel('LUẬN GIẢI CHUYÊN SÂU'),
          const SizedBox(height: 10),
          switch (state.phase) {
            KdInterpretPhase.running => const _Running(),
            KdInterpretPhase.done => _Done(state: state),
            _ => _Locked(failure: state),
          },
        ],
      ),
    );
  }
}

class _Locked extends ConsumerWidget {
  const _Locked({required this.failure});

  final KdInterpretState failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(authSessionUserIdProvider) != null;
    final ent = ref.watch(kdEntitlementProvider);
    final domain = ref.watch(kdResultProvider.select((r) => r?.domain));
    final hasRequest = ref.watch(
      kdResultProvider.select((r) => r?.request != null),
    );
    final entitlement = ent.entitlement;
    final label = !signedIn
        ? 'Đăng nhập để luận giải'
        : ent.purchasing
        ? 'Đang mua combo…'
        : entitlement == null && ent.loading
        ? 'Đang kiểm tra quyền lợi…'
        : 'Luận giải${_priceSuffix(entitlement)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'AI đọc riêng lá quẻ của bạn theo đúng câu hỏi, kết hợp Bản quái, '
          'Biến quái và bảng Nạp Giáp để đưa ra lời khuyên cụ thể.',
          style: HeritageText.sans(
            size: 13,
            color: HeritageColors.inkLabel,
            height: 1.55,
          ),
        ),
        if (failure.phase == KdInterpretPhase.failed) ...[
          const SizedBox(height: 12),
          _Failure(state: failure),
        ],
        if (domain != null && signedIn && hasRequest) ...[
          const SizedBox(height: 14),
          const KdSectionLabel('LĨNH VỰC'),
          const SizedBox(height: 8),
          KdDomainChips(
            selected: domain,
            onSelect: ref.read(kdResultProvider.notifier).setDomain,
          ),
        ],
        const SizedBox(height: 16),
        if (hasRequest)
          HeritageCapsButton(
            label: label,
            expand: true,
            leading: Icons.auto_awesome_outlined,
            onPressed:
                signedIn &&
                    (ent.purchasing || (entitlement == null && ent.loading))
                ? null
                : () => KdResultActions.interpret(context, ref),
          )
        else
          Text(
            'Lá quẻ đã lưu từ trước chưa có bài luận. Hãy gieo quẻ mới để '
            'luận giải.',
            style: HeritageText.sans(
              size: 12.5,
              color: HeritageColors.inkMuted,
            ),
          ),
        if (signedIn && entitlement == null && ent.error != null) ...[
          const SizedBox(height: 8),
          Text(
            ent.error!.message,
            style: HeritageText.sans(size: 12, color: HeritageColors.crimson),
          ),
        ],
      ],
    );
  }

  static String _priceSuffix(KdEntitlement? e) {
    if (e == null) return '';
    return switch (e.nextChargeSource) {
      KdChargeSource.packCredit => ' · dùng 1 lượt combo',
      KdChargeSource.membershipFree ||
      KdChargeSource.unlimited => ' · miễn phí',
      _ => ' · ${kdCoinText(e.nextInterpretCost)} Xu',
    };
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.state});

  final KdInterpretState state;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: HeritageColors.crimson.withValues(alpha: .08),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: HeritageColors.crimson.withValues(alpha: .4)),
    ),
    child: Text(
      state.uncertain
          ? 'Chưa nhận được bài luận giải. ${state.error?.message ?? ''}\n'
                'Hãy xem lại số dư ở trên rồi bấm Luận giải để thử lại; app '
                'không tự gửi lại để tránh trừ Xu hai lần.'
          : (state.error?.message ?? 'Chưa luận giải được. Vui lòng thử lại.'),
      style: HeritageText.sans(
        size: 12.5,
        color: HeritageColors.crimson,
        height: 1.5,
      ),
    ),
  );
}

class _Running extends StatelessWidget {
  const _Running();

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: 'AI đang luận giải lá quẻ, xin chờ',
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          // Có thể chờ tới một phút: dùng vòng chờ nhẹ (~12 khung/giây), không
          // dùng vòng quay liên tục 60 khung/giây làm máy nóng lên.
          const HeritageSpinner(size: 28),
          const SizedBox(height: 12),
          Text(
            'AI đang luận giải lá quẻ của bạn…',
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 13.5,
              weight: 700,
              color: HeritageColors.crimson,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Có thể mất tới một phút. Xin đừng thoát màn hình này.',
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 12,
              color: HeritageColors.inkMuted,
              height: 1.45,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Done extends StatelessWidget {
  const _Done({required this.state});

  final KdInterpretState state;

  @override
  Widget build(BuildContext context) {
    final meta = [
      if (state.domainLabel.isNotEmpty) state.domainLabel,
      if (state.coinCost > 0)
        'Đã dùng ${kdCoinText(state.coinCost)} Xu'
      else if (state.chargeSource == KdChargeSource.packCredit)
        'Đã dùng 1 lượt combo',
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (meta.isNotEmpty) ...[
          Text(
            meta,
            style: HeritageText.sans(
              size: 11.5,
              color: HeritageColors.inkMuted,
            ),
          ),
          const SizedBox(height: 10),
        ],
        ChatAnswerBody(text: state.text),
      ],
    );
  }
}
