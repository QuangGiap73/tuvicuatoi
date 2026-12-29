import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../../unlock/presentation/widgets/unlock_balance_bar.dart';
import '../../../domain/kd_entitlement.dart';
import '../../../domain/kd_interpretation.dart';

/// Lựa chọn của người dùng ở bảng xác nhận luận giải (BS-04).
enum KdUnlockChoice { interpret, buyPack, topUp }

String kdCoinText(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return '${value < 0 ? '-' : ''}$buffer';
}

/// Bảng xác nhận trước khi luận giải: nói rõ lần này tốn gì (Xu, lượt combo
/// hay miễn phí), số dư còn lại và lối mua combo 5 lượt. **Không trừ gì cho
/// tới khi người dùng bấm nút chính.**
Future<KdUnlockChoice?> showKdUnlockSheet(
  BuildContext context, {
  required KdEntitlement entitlement,
  required KdDomain domain,
  required String question,
  bool purchasing = false,
}) => showModalBottomSheet<KdUnlockChoice>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (_) => _UnlockSheet(
    entitlement: entitlement,
    domain: domain,
    question: question,
    purchasing: purchasing,
  ),
);

class _UnlockSheet extends StatelessWidget {
  const _UnlockSheet({
    required this.entitlement,
    required this.domain,
    required this.question,
    required this.purchasing,
  });

  final KdEntitlement entitlement;
  final KdDomain domain;
  final String question;
  final bool purchasing;

  String get _priceLine => switch (entitlement.nextChargeSource) {
    KdChargeSource.packCredit =>
      'Dùng 1 lượt combo (còn ${entitlement.packCredits} lượt)',
    KdChargeSource.membershipFree =>
      'Miễn phí theo gói thành viên '
          '(còn ${entitlement.monthlyFreeRemaining} lượt tháng này)',
    KdChargeSource.unlimited => 'Không giới hạn theo gói của bạn',
    _ => '${kdCoinText(entitlement.nextInterpretCost)} Xu',
  };

  @override
  Widget build(BuildContext context) {
    final free = entitlement.nextChargeSource.isFree;
    final canAfford = entitlement.canAffordNext;
    final cost = entitlement.nextInterpretCost;
    final canBuyPack =
        !free &&
        !purchasing &&
        entitlement.coinBalance >= entitlement.pack5Cost;
    return HeritageSheetFrame(
      title: 'Luận giải chuyên sâu',
      // Chữ lớn + màn hẹp: cho cuộn thay vì tràn đáy.
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .66,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HeritageFrame(
                style: HeritageFrameStyle.cardCompact,
                fillWidth: true,
                shadow: false,
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '“$question”',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.serif(
                        size: 13.5,
                        weight: 500,
                        color: HeritageColors.inkLabel,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Lĩnh vực: ${domain.label}',
                      style: HeritageText.sans(
                        size: 12,
                        color: HeritageColors.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _priceLine,
                      style: HeritageText.sans(
                        size: 16,
                        weight: 700,
                        color: HeritageColors.crimson,
                      ),
                    ),
                  ],
                ),
              ),
              if (!free) ...[
                const SizedBox(height: 12),
                UnlockBalanceBar(
                  balance: entitlement.coinBalance,
                  balanceAfter: entitlement.coinBalance - cost,
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: HeritageCapsButton(
                      label: 'Để sau',
                      tone: HeritageTone.gold,
                      expand: true,
                      fontSize: 12,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: HeritageCapsButton(
                      label: !canAfford
                          ? 'Nạp thêm Xu'
                          : free
                          ? 'Luận giải ngay'
                          : 'Luận giải · ${kdCoinText(cost)} Xu',
                      expand: true,
                      fontSize: 12,
                      onPressed: () => Navigator.of(context).pop(
                        canAfford
                            ? KdUnlockChoice.interpret
                            : KdUnlockChoice.topUp,
                      ),
                    ),
                  ),
                ],
              ),
              if (!free) ...[
                const SizedBox(height: 6),
                _PackLink(
                  entitlement: entitlement,
                  enabled: canBuyPack,
                  onTap: () =>
                      Navigator.of(context).pop(KdUnlockChoice.buyPack),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PackLink extends StatelessWidget {
  const _PackLink({
    required this.entitlement,
    required this.enabled,
    required this.onTap,
  });

  final KdEntitlement entitlement;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final missing = entitlement.pack5Cost - entitlement.coinBalance;
    final label =
        'Mua combo ${entitlement.pack5Credits} lượt · '
        '${kdCoinText(entitlement.pack5Cost)} Xu (tiết kiệm 20%)';
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Center(
            child: Text(
              enabled || missing <= 0
                  ? label
                  : '$label\nCần thêm ${kdCoinText(missing)} Xu',
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 12.5,
                weight: 600,
                color: enabled
                    ? HeritageColors.crimson
                    : HeritageColors.inkMuted,
                height: 1.4,
              ).copyWith(decoration: TextDecoration.underline),
            ),
          ),
        ),
      ),
    );
  }
}
